import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';

import 'qrcode_scanner_dialog_platform_interface.dart';

/// An implementation of [QrBarCodeScannerDialogPlatform] that uses method channels.
class MethodChannelQrCodeScannerDialog extends QrCodeScannerDialogPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('qr_bar_code_scanner_dialog');

  @override
  Future<String?> getPlatformVersion() async {
    final version =
        await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }

  @override
  void scanBarOrQrCode({
    BuildContext? context,
    required Function(String? code) onScanSuccess,
    bool? switchCamera,
    CameraFacing? cameraFacing,
    BoxDecoration? decoration,
    double? size,
    void Function()? switchCameraAction,
    Widget? actions,
    Function(CameraFacing)? onCameraChanged,
  }) {
    /// context is required to show alert in non-web platforms
    assert(context != null);

    showDialog(
        context: context!,
        builder: (context) => Container(
              alignment: Alignment.center,
              child: Container(
                height: size ?? 500,
                width: size ?? 500,
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(2),
                decoration: decoration ??
                    BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                child: ScannerWidget(
                  onScanSuccess: (code) {
                    if (code != null) {
                      Navigator.pop(context);
                      onScanSuccess(code);
                    }
                  },
                  cameraFacing: cameraFacing ?? CameraFacing.back,
                  actions: actions,
                  switchCamera: switchCamera ?? true,
                  onCameraChanged: onCameraChanged,
                ),
              ),
            ));
  }
}

class ScannerWidget extends StatefulWidget {
  final void Function(String? code) onScanSuccess;
  final CameraFacing cameraFacing;
  final Widget? actions;
  final bool switchCamera;
  final Function(CameraFacing)? onCameraChanged;

  const ScannerWidget({
    super.key,
    required this.onScanSuccess,
    required this.cameraFacing,
    required this.switchCamera,
    this.actions,
    this.onCameraChanged,
  });

  @override
  createState() => _ScannerWidgetState();
}

class _ScannerWidgetState extends State<ScannerWidget> {
  GlobalKey qrKey = GlobalKey(debugLabel: 'scanner');
  QRViewController? controller;
  bool isScanned = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void reassemble() {
    super.reassemble();
    if (Platform.isAndroid) {
      controller?.pauseCamera();
    } else if (Platform.isIOS) {
      controller?.resumeCamera();
    }
  }

  @override
  void dispose() {
    /// dispose the controller
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(
              children: [
                _buildQrView(context),
                if (widget.switchCamera)
                  Align(
                    alignment: Alignment.bottomRight,
                    child: IconButton(
                      onPressed: () {
                        setState(() {
                          CameraFacing cameraFacing =
                              widget.cameraFacing == CameraFacing.back
                                  ? CameraFacing.front
                                  : CameraFacing.back;
                          if (widget.onCameraChanged != null) {
                            widget.onCameraChanged!(cameraFacing);
                          }
                          controller?.flipCamera();
                        });
                      },
                      icon: const Icon(
                        Icons.cameraswitch_outlined,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (widget.actions != null) widget.actions!,
      ],
    );
  }

  Widget _buildQrView(BuildContext context) {
    double smallestDimension = min(
        MediaQuery.of(context).size.width, MediaQuery.of(context).size.height);

    smallestDimension = min(smallestDimension, 550);

    return QRView(
      key: qrKey,
      cameraFacing: widget.cameraFacing,
      onQRViewCreated: (controller) {
        _onQRViewCreated(controller);
      },
      overlay: QrScannerOverlayShape(
          borderColor: Colors.black,
          borderRadius: 10,
          borderLength: 30,
          borderWidth: 10,
          cutOutSize: smallestDimension - 140),
    );
  }

  void _onQRViewCreated(QRViewController controller) {
    this.controller = controller;
    controller.scannedDataStream.listen((Barcode scanData) async {
      if (!isScanned) {
        isScanned = true;
        widget.onScanSuccess(scanData.code);
      }
    });
  }
}
