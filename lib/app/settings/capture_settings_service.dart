import 'package:shared_preferences/shared_preferences.dart';

class CaptureSettings {
  const CaptureSettings({
    required this.faceOverlayEnabled,
    required this.faceVisibilityEnabled,
    required this.faceCameraLens,
    required this.qrCameraFacing,
  });

  static const cameraFront = 'front';
  static const cameraBack = 'back';

  static const defaults = CaptureSettings(
    faceOverlayEnabled: true,
    faceVisibilityEnabled: true,
    faceCameraLens: cameraBack,
    qrCameraFacing: cameraFront,
  );

  final bool faceOverlayEnabled;
  final bool faceVisibilityEnabled;
  final String faceCameraLens;
  final String qrCameraFacing;
}

class CaptureSettingsService {
  static const _overlayKey = 'capture_face_overlay_enabled';
  static const _visibilityKey = 'capture_face_visibility_enabled';
  static const _faceCameraKey = 'capture_face_camera_lens';
  static const _qrCameraKey = 'qr_camera_facing';

  Future<CaptureSettings> load() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final faceLens = preferences.getString(_faceCameraKey);
      final qrFacing = preferences.getString(_qrCameraKey);
      return CaptureSettings(
        faceOverlayEnabled: preferences.getBool(_overlayKey) ??
            CaptureSettings.defaults.faceOverlayEnabled,
        faceVisibilityEnabled: preferences.getBool(_visibilityKey) ??
            CaptureSettings.defaults.faceVisibilityEnabled,
        faceCameraLens: faceLens == CaptureSettings.cameraFront
            ? CaptureSettings.cameraFront
            : CaptureSettings.cameraBack,
        qrCameraFacing: qrFacing == CaptureSettings.cameraBack
            ? CaptureSettings.cameraBack
            : CaptureSettings.cameraFront,
      );
    } catch (_) {
      return CaptureSettings.defaults;
    }
  }

  Future<void> setFaceOverlayEnabled(bool enabled) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool(_overlayKey, enabled);
    } catch (_) {
      return;
    }
  }

  Future<void> setFaceVisibilityEnabled(bool enabled) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool(_visibilityKey, enabled);
    } catch (_) {
      return;
    }
  }

  Future<void> setFaceCameraLens(String lens) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(_faceCameraKey, lens);
    } catch (_) {
      return;
    }
  }

  Future<void> setQrCameraFacing(String facing) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(_qrCameraKey, facing);
    } catch (_) {
      return;
    }
  }
}
