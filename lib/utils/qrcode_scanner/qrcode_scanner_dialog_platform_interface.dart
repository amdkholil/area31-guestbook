import 'package:flutter/widgets.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';

import 'qrcode_scanner_dialog_method_channel.dart';

abstract class QrCodeScannerDialogPlatform extends PlatformInterface {
  /// Constructs a QrCodeScannerDialogPlatform.
  QrCodeScannerDialogPlatform() : super(token: _token);

  static final Object _token = Object();

  static QrCodeScannerDialogPlatform _instance =
      MethodChannelQrCodeScannerDialog();

  /// The default instance of [QrCodeScannerDialogPlatform] to use.
  ///
  /// Defaults to [MethodChannelQrBarCodeScannerDialog].
  static QrCodeScannerDialogPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [QrCodeScannerDialogPlatform] when
  /// they register themselves.
  static set instance(QrCodeScannerDialogPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }

  void scanBarOrQrCode({
    BuildContext? context,
    required Function(String?) onScanSuccess,
    CameraFacing? cameraFacing,
    BoxDecoration? decoration,
    double? size,
    bool? switchCamera,
    void Function()? switchCameraAction,
    Widget? actions,
    Function(CameraFacing)? onCameraChanged,
  }) {
    throw UnimplementedError('scanBarOrQrCodeWeb() has not been implemented.');
  }
}
