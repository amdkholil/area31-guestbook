import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

/// A camera frame prepared for ML Kit plus the size of the upright image.
class FaceFrame {
  const FaceFrame({
    required this.inputImage,
    required this.uprightSize,
  });

  final InputImage inputImage;
  final Size uprightSize;
}

class FaceDetectionService {
  FaceDetectionService({bool accurate = true})
      : _detector = FaceDetector(
          options: FaceDetectorOptions(
            enableContours: false,
            enableLandmarks: false,
            enableClassification: false,
            enableTracking: true,
            performanceMode:
                accurate ? FaceDetectorMode.accurate : FaceDetectorMode.fast,
            minFaceSize: 0.05,
          ),
        );

  final FaceDetector _detector;
  bool _loggedFormat = false;

  /// Converts a camera frame into an ML Kit input image.
  ///
  /// Handles NV21, BGRA8888, and YUV420. The camera plugin on Android can
  /// report YUV420 even when the underlying buffer is NV21-compatible, so a
  /// single-plane YUV420 frame is treated as NV21.
  FaceFrame? createFrame({
    required CameraImage image,
    required CameraDescription camera,
    required DeviceOrientation deviceOrientation,
  }) {
    final frameBytes = _frameBytes(image);
    if (frameBytes == null) return null;

    final rotation = _rotationFor(camera, deviceOrientation);
    final plane = image.planes.first;
    final metadata = InputImageMetadata(
      size: Size(image.width.toDouble(), image.height.toDouble()),
      rotation: rotation,
      format: frameBytes.format,
      bytesPerRow: frameBytes.bytesPerRow,
    );

    final isQuarterTurn = rotation == InputImageRotation.rotation90deg ||
        rotation == InputImageRotation.rotation270deg;
    final uprightSize = isQuarterTurn
        ? Size(image.height.toDouble(), image.width.toDouble())
        : Size(image.width.toDouble(), image.height.toDouble());

    if (kDebugMode && !_loggedFormat) {
      _loggedFormat = true;
      debugPrint(
        '[FaceDetection] format=${image.format.group} '
        'raw=${image.format.raw} size=${image.width}x${image.height} '
        'planes=${image.planes.length} bytesPerRow=${plane.bytesPerRow} '
        'rotation=${rotation.name} upright=$uprightSize',
      );
    }

    return FaceFrame(
      inputImage: InputImage.fromBytes(
        bytes: frameBytes.bytes,
        metadata: metadata,
      ),
      uprightSize: uprightSize,
    );
  }

  Future<List<Face>> detect(FaceFrame frame) {
    return _detector.processImage(frame.inputImage);
  }

  Future<void> dispose() => _detector.close();

  _FrameBytes? _frameBytes(CameraImage image) {
    if (image.planes.isEmpty) return null;

    final plane = image.planes.first;

    switch (image.format.group) {
      case ImageFormatGroup.nv21:
        return _FrameBytes(
          image.planes.first.bytes,
          InputImageFormat.nv21,
          plane.bytesPerRow,
        );
      case ImageFormatGroup.bgra8888:
        return _FrameBytes(
          image.planes.first.bytes,
          InputImageFormat.bgra8888,
          plane.bytesPerRow,
        );
      case ImageFormatGroup.yuv420:
        if (image.planes.length >= 3) {
          // Android CameraX sometimes reports YUV420 but delivers an
          // NV21-compatible buffer. Three planes still need conversion.
          if (defaultTargetPlatform == TargetPlatform.android) {
            return _FrameBytes(
              _yuv420ToNv21(image),
              InputImageFormat.nv21,
              image.width,
            );
          }
          return null;
        }
        return _FrameBytes(
          image.planes.first.bytes,
          InputImageFormat.nv21,
          plane.bytesPerRow,
        );
      case ImageFormatGroup.unknown:
        // android.graphics.ImageFormat.NV21
        if (image.format.raw == 17) {
          return _FrameBytes(
            image.planes.first.bytes,
            InputImageFormat.nv21,
            plane.bytesPerRow,
          );
        }
        return null;
      case ImageFormatGroup.jpeg:
        return null;
    }
  }

  Uint8List _yuv420ToNv21(CameraImage image) {
    final width = image.width;
    final height = image.height;
    final yPlane = image.planes[0];
    final uPlane = image.planes[1];
    final vPlane = image.planes[2];

    final ySize = width * height;
    final chromaHeight = (height + 1) ~/ 2;
    final chromaWidth = (width + 1) ~/ 2;
    final nv21 = Uint8List(ySize + chromaWidth * chromaHeight * 2);

    var offset = 0;
    for (var row = 0; row < height; row++) {
      final start = row * yPlane.bytesPerRow;
      final end = start + width;
      if (end > yPlane.bytes.length) break;
      nv21.setRange(offset, offset + width, yPlane.bytes, start);
      offset += width;
    }

    final uPixelStride = uPlane.bytesPerPixel ?? 1;
    final vPixelStride = vPlane.bytesPerPixel ?? 1;
    var uvOffset = ySize;
    for (var row = 0; row < chromaHeight; row++) {
      final uRowStart = row * uPlane.bytesPerRow;
      final vRowStart = row * vPlane.bytesPerRow;
      for (var col = 0; col < chromaWidth; col++) {
        final uIndex = uRowStart + col * uPixelStride;
        final vIndex = vRowStart + col * vPixelStride;
        if (uIndex >= uPlane.bytes.length || vIndex >= vPlane.bytes.length) {
          break;
        }
        nv21[uvOffset++] = vPlane.bytes[vIndex];
        nv21[uvOffset++] = uPlane.bytes[uIndex];
      }
    }

    return nv21;
  }

  InputImageRotation _rotationFor(
    CameraDescription camera,
    DeviceOrientation orientation,
  ) {
    final compensation = _rotationCompensation(orientation);
    final degrees = camera.lensDirection == CameraLensDirection.front
        ? (camera.sensorOrientation + compensation) % 360
        : (camera.sensorOrientation - compensation + 360) % 360;

    return InputImageRotationValue.fromRawValue(degrees) ??
        InputImageRotation.rotation0deg;
  }

  int _rotationCompensation(DeviceOrientation orientation) {
    switch (orientation) {
      case DeviceOrientation.portraitUp:
        return 0;
      case DeviceOrientation.landscapeLeft:
        return 90;
      case DeviceOrientation.portraitDown:
        return 180;
      case DeviceOrientation.landscapeRight:
        return 270;
    }
  }
}

class _FrameBytes {
  const _FrameBytes(this.bytes, this.format, this.bytesPerRow);

  final Uint8List bytes;
  final InputImageFormat format;
  final int bytesPerRow;
}
