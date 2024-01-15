import 'package:qr_code_scanner/qr_code_scanner.dart';

import 'qrcode_scanner_dialog_platform_interface.dart';

import 'package:flutter/widgets.dart';
export 'package:qr_code_scanner/src/types/camera.dart';

class QrCodeScannerDialog {
  Future<String?> getPlatformVersion() {
    return QrCodeScannerDialogPlatform.instance.getPlatformVersion();
  }

  void getScannedQrBarCode({
    BuildContext? context,
    required Function(String?) onCode,
    CameraFacing? cameraFacing,
    BoxDecoration? decoration,
    double? size,
    bool switchCamera = false,
    void Function()? switchCameraAction,
    Widget? actions,
    Function(CameraFacing)? onCameraChanged,
  }) {
    QrCodeScannerDialogPlatform.instance.scanBarOrQrCode(
      context: context,
      onScanSuccess: onCode,
      cameraFacing: cameraFacing,
      decoration: decoration,
      size: size,
      switchCamera: switchCamera,
      switchCameraAction: switchCameraAction,
      actions: actions,
      onCameraChanged: onCameraChanged,
    );
  }
}
