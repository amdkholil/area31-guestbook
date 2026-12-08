import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:guestbook/app/capture/face_detection_service.dart';
import 'package:guestbook/app/capture/face_overlay_painter.dart';
import 'package:guestbook/app/capture/face_selection.dart';
import 'package:guestbook/app/capture/face_visibility.dart';
import 'package:guestbook/app/settings/capture_settings_service.dart';

const _gold = Color(0xFFC9C94F);
const _muted = Color(0xFFA7AD9E);

enum FaceCaptureMode {
  checkIn,
  checkOut;

  String get title =>
      this == FaceCaptureMode.checkIn ? 'Check In' : 'Check Out';
}

class FaceCapturePage extends StatefulWidget {
  const FaceCapturePage({
    super.key,
    required this.mode,
    this.faceOverlayEnabled = true,
    this.faceVisibilityEnabled = true,
  });

  final FaceCaptureMode mode;
  final bool faceOverlayEnabled;
  final bool faceVisibilityEnabled;

  @override
  State<FaceCapturePage> createState() => _FaceCapturePageState();
}

class _FaceCapturePageState extends State<FaceCapturePage>
    with WidgetsBindingObserver {
  late final FaceDetectionService _detectionService;
  final CaptureSettingsService _settingsService = CaptureSettingsService();
  final FaceSelectionController _selectionController =
      FaceSelectionController();
  final FaceVisibilityEvaluator _visibilityEvaluator =
      const FaceVisibilityEvaluator();
  final FaceVisibilityController _visibilityController =
      FaceVisibilityController();

  List<CameraDescription>? _cameras;
  CameraDescription? _selectedCamera;
  CameraController? _controller;
  bool _initializing = true;
  bool _processing = false;
  bool _capturing = false;
  bool _mirrorOverlay = false;
  bool _loggedUnsupportedFrame = false;
  String? _error;
  String? _debugFormat;
  int? _lastFaceCount;

  List<FaceCandidate> _faces = const [];
  Size _uprightSize = Size.zero;
  int? _primaryId;
  FaceVisibilityResult? _visibility;

  bool get _hasValidFace =>
      _selectionController.validFaces(_faces, _uprightSize).isNotEmpty;

  @override
  void initState() {
    super.initState();
    _detectionService = FaceDetectionService(
      accurate: widget.faceVisibilityEnabled,
    );
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      unawaited(_disposeCamera());
    } else if (state == AppLifecycleState.resumed &&
        _controller == null &&
        !_initializing) {
      unawaited(_initializeCamera());
    }
  }

  Future<void> _initializeCamera({CameraDescription? camera}) async {
    if (!mounted) return;
    setState(() {
      _initializing = true;
      _error = null;
    });

    await _disposeCamera();
    if (!mounted) return;

    _selectionController.reset();
    _visibilityController.reset();
    _faces = const [];
    _primaryId = null;
    _uprightSize = Size.zero;
    _visibility = null;
    _lastFaceCount = null;
    _processing = false;

    try {
      final settings = await _settingsService.load();
      _cameras ??= await availableCameras();
      final cameras = _cameras!;
      if (cameras.isEmpty) {
        throw CameraException('noCamera', 'Kamera tidak ditemukan.');
      }

      final selectedCamera = camera ??
          _selectedCamera ??
          _defaultCamera(cameras, settings.faceCameraLens);
      _selectedCamera = selectedCamera;
      final imageFormat = defaultTargetPlatform == TargetPlatform.android
          ? ImageFormatGroup.yuv420
          : ImageFormatGroup.bgra8888;
      final controller = CameraController(
        selectedCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: imageFormat,
      );

      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }

      _controller = controller;
      _mirrorOverlay =
          selectedCamera.lensDirection == CameraLensDirection.front;
      await controller.startImageStream(_onCameraImage);
      await _settingsService.setFaceCameraLens(
        selectedCamera.lensDirection == CameraLensDirection.front
            ? CaptureSettings.cameraFront
            : CaptureSettings.cameraBack,
      );

      if (!mounted) return;
      setState(() => _initializing = false);
    } on CameraException catch (error) {
      if (!mounted) return;
      setState(() {
        _initializing = false;
        _error = error.description ?? 'Kamera tidak dapat dibuka.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _initializing = false;
        _error = 'Kamera tidak dapat dibuka.';
      });
    }
  }

  CameraDescription _defaultCamera(
    List<CameraDescription> cameras,
    String savedLens,
  ) {
    final desiredLens = savedLens == CaptureSettings.cameraFront
        ? CameraLensDirection.front
        : CameraLensDirection.back;
    return cameras.firstWhere(
      (camera) => camera.lensDirection == desiredLens,
      orElse: () => cameras.first,
    );
  }

  Future<void> _switchCamera() async {
    final cameras = _cameras;
    if (_initializing || cameras == null || cameras.length < 2) return;

    final current = _selectedCamera;
    final desiredDirection = current?.lensDirection == CameraLensDirection.back
        ? CameraLensDirection.front
        : CameraLensDirection.back;
    final next = cameras.firstWhere(
      (camera) => camera.lensDirection == desiredDirection,
      orElse: () => cameras.firstWhere(
        (camera) => camera.name != current?.name,
        orElse: () => cameras.first,
      ),
    );
    if (next.name == current?.name) return;

    await _initializeCamera(camera: next);
  }

  Future<void> _onCameraImage(CameraImage image) async {
    if (_processing || _capturing) return;

    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    if (kDebugMode) {
      final formatInfo =
          '${image.format.group.name}/${image.format.raw} ${image.width}x${image.height}';
      if (_debugFormat != formatInfo) {
        _debugFormat = formatInfo;
        if (mounted) setState(() {});
      }
    }

    final frame = _detectionService.createFrame(
      image: image,
      camera: controller.description,
      deviceOrientation: controller.value.deviceOrientation,
    );
    if (frame == null) {
      if (kDebugMode && !_loggedUnsupportedFrame) {
        _loggedUnsupportedFrame = true;
        debugPrint(
          '[FaceCapture] Unsupported frame: format=${image.format.group} '
          'raw=${image.format.raw} planes=${image.planes.length}',
        );
      }
      return;
    }

    _processing = true;
    try {
      final faces = await _detectionService.detect(frame);
      if (!mounted) return;

      if (kDebugMode && _lastFaceCount != faces.length) {
        _lastFaceCount = faces.length;
        debugPrint(
          '[FaceCapture] faces=${faces.length} image=${frame.uprightSize}',
        );
      }

      final candidates = <FaceCandidate>[];
      for (var index = 0; index < faces.length; index++) {
        final face = faces[index];
        candidates.add(
          FaceCandidate(
            id: face.trackingId ?? -(index + 1),
            bounds: face.boundingBox,
            yaw: face.headEulerAngleY,
            pitch: face.headEulerAngleX,
            roll: face.headEulerAngleZ,
          ),
        );
      }

      final result = _selectionController.update(
        faces: candidates,
        imageSize: frame.uprightSize,
        now: DateTime.now(),
      );

      FaceVisibilityResult? visibility;
      if (widget.faceVisibilityEnabled && result.primary != null) {
        final evaluated = _visibilityEvaluator.evaluate(
          result.primary!,
          frame.uprightSize,
        );
        visibility = _visibilityController.update(evaluated, DateTime.now());
      } else {
        _visibilityController.reset();
      }

      if (!mounted) return;
      setState(() {
        _faces = candidates;
        _uprightSize = frame.uprightSize;
        _primaryId = result.primary?.id;
        _visibility = visibility;
      });
    } catch (error) {
      // Transient detection failures should not break the preview.
      if (kDebugMode) {
        debugPrint('[FaceCapture] Detection failed: $error');
      }
    } finally {
      _processing = false;
    }
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null ||
        !controller.value.isInitialized ||
        _capturing ||
        !_hasValidFace) {
      return;
    }

    setState(() => _capturing = true);
    try {
      if (controller.value.isStreamingImages) {
        await controller.stopImageStream();
      }
      final picture = await controller.takePicture();
      if (!mounted) return;
      Navigator.of(context).pop(File(picture.path));
    } on CameraException catch (error) {
      if (!mounted) return;
      setState(() => _capturing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.description ?? 'Gagal mengambil foto.')),
      );
      await _restartStream();
    }
  }

  Future<void> _restartStream() async {
    final controller = _controller;
    if (controller == null ||
        !controller.value.isInitialized ||
        controller.value.isStreamingImages) {
      return;
    }
    try {
      await controller.startImageStream(_onCameraImage);
    } catch (_) {
      // The next lifecycle event or retry can recover the preview.
    }
  }

  Future<void> _disposeCamera() async {
    final controller = _controller;
    _controller = null;
    if (controller == null) return;

    try {
      if (controller.value.isStreamingImages) {
        await controller.stopImageStream();
      }
    } catch (_) {
      // Ignore teardown errors.
    }
    try {
      await controller.dispose();
    } catch (_) {
      // Ignore teardown errors.
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_disposeCamera());
    unawaited(_detectionService.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_initializing || (_controller == null && _error == null)) {
      return const Scaffold(
        backgroundColor: Color(0xFF050705),
        body: Center(child: CircularProgressIndicator(color: _gold)),
      );
    }

    if (_error != null || _controller == null) {
      return _buildError();
    }

    final controller = _controller!;
    return Scaffold(
      backgroundColor: const Color(0xFF050705),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: ColoredBox(
                    color: const Color(0xFF0D140F),
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: _previewAspectRatio(controller),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CameraPreview(controller),
                            Positioned.fill(
                              child: IgnorePointer(
                                child: CustomPaint(
                                  painter: _FacePositionGuidePainter(
                                    color: _hasValidFace
                                        ? const Color(0x6622C55E)
                                        : const Color(0x77C9C94F),
                                  ),
                                ),
                              ),
                            ),
                            if (widget.faceOverlayEnabled)
                              CustomPaint(
                                painter: FaceOverlayPainter(
                                  faces: _faces,
                                  primaryId: _primaryId,
                                  imageSize: _uprightSize,
                                  mirrorX: _mirrorOverlay,
                                ),
                              ),
                            Positioned(
                              top: 16,
                              left: 0,
                              right: 0,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Center(child: _buildBadge(_hasValidFace)),
                                  if (widget.faceVisibilityEnabled &&
                                      _visibility != null) ...[
                                    const SizedBox(height: 8),
                                    Center(
                                      child: _buildVisibilityChip(_visibility!),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (!_hasValidFace)
                              const Positioned(
                                left: 20,
                                right: 20,
                                bottom: 18,
                                child: Text(
                                  'Posisikan wajah di dalam bingkai',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            if (kDebugMode)
                              Positioned(
                                left: 8,
                                bottom: 4,
                                child: Text(
                                  'fmt=${_debugFormat ?? '-'} '
                                  'faces=${_faces.length} '
                                  'vis=${_visibility?.issues.map((issue) => issue.name).join("+") ?? "-"}',
                                  style: const TextStyle(
                                    color: Colors.white54,
                                    fontSize: 8,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    button: true,
                    label: 'Ambil foto',
                    child: SizedBox(
                      width: 80,
                      height: 80,
                      child: ElevatedButton(
                        onPressed:
                            _hasValidFace && !_capturing ? _capture : null,
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          backgroundColor: _gold,
                          foregroundColor: Colors.black,
                          disabledBackgroundColor: Colors.white12,
                          disabledForegroundColor: Colors.white38,
                          shape: const CircleBorder(),
                        ),
                        child: _capturing
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.black,
                                ),
                              )
                            : const Icon(Icons.camera_alt, size: 30),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Ambil Foto',
                    style: TextStyle(color: _muted, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _previewAspectRatio(CameraController controller) {
    final value = controller.value;
    final isLandscape =
        value.deviceOrientation == DeviceOrientation.landscapeLeft ||
            value.deviceOrientation == DeviceOrientation.landscapeRight;
    return isLandscape ? value.aspectRatio : 1 / value.aspectRatio;
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close, color: Colors.white),
            tooltip: 'Batal',
          ),
          Expanded(
            child: Center(
              child: Text(
                widget.mode.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ),
          ),
          if ((_cameras?.length ?? 0) > 1)
            IconButton(
              onPressed: _initializing ? null : _switchCamera,
              icon: const Icon(
                Icons.cameraswitch_outlined,
                color: Colors.white,
              ),
              tooltip: 'Ganti kamera',
            )
          else
            const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildVisibilityChip(FaceVisibilityResult result) {
    final full = result.isFull;
    final background = full ? Colors.green.shade600 : _gold;
    final foreground = full ? Colors.white : Colors.black87;
    final reasons = result.issues.map(_visibilityLabel).join(', ');

    return Container(
      constraints: const BoxConstraints(maxWidth: 340),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            full ? 'Wajah terlihat penuh' : 'Wajah terlihat sebagian',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: foreground,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          if (!full)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                reasons,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: foreground.withValues(alpha: 0.8),
                  fontSize: 11,
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _visibilityLabel(FaceVisibilityIssue issue) {
    switch (issue) {
      case FaceVisibilityIssue.cropped:
        return 'terpotong';
      case FaceVisibilityIssue.tooFar:
        return 'terlalu jauh';
      case FaceVisibilityIssue.turned:
        return 'menoleh';
      case FaceVisibilityIssue.pitched:
        return 'arah pandang vertikal';
      case FaceVisibilityIssue.tilted:
        return 'kepala miring';
    }
  }

  Widget _buildBadge(bool detected) {
    final color = detected ? Colors.green.shade600 : Colors.red.shade600;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            detected ? Icons.face : Icons.face_retouching_off,
            color: Colors.white,
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(
            detected ? 'Wajah terdeteksi' : 'Wajah tidak terdeteksi',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.no_photography,
                    color: Colors.white54, size: 48),
                const SizedBox(height: 16),
                Text(
                  _error ?? 'Kamera tidak dapat dibuka.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _initializeCamera,
                  child: const Text('Coba lagi'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Kembali'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FacePositionGuidePainter extends CustomPainter {
  const _FacePositionGuidePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final width = (size.width * 0.64).clamp(180.0, 240.0).toDouble();
    final height = (size.height * 0.44).clamp(230.0, 320.0).toDouble();
    final rect = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: width,
      height: height,
    );

    final outer = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = color;
    canvas.drawOval(rect, outer);

    final inner = Rect.fromCenter(
      center: rect.center,
      width: rect.width - 8,
      height: rect.height - 8,
    );
    final innerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color.withValues(alpha: color.a * 0.4);
    canvas.drawOval(inner, innerPaint);
  }

  @override
  bool shouldRepaint(covariant _FacePositionGuidePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
