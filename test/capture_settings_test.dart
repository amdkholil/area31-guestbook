import 'package:flutter_test/flutter_test.dart';
import 'package:guestbook/app/settings/capture_settings_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('loads enabled defaults when nothing is stored', () async {
    final settings = await CaptureSettingsService().load();

    expect(settings.faceOverlayEnabled, isTrue);
    expect(settings.faceVisibilityEnabled, isTrue);
    expect(settings.faceCameraLens, CaptureSettings.cameraBack);
    expect(settings.qrCameraFacing, CaptureSettings.cameraFront);
  });

  test('persists and reloads both preferences', () async {
    final service = CaptureSettingsService();
    await service.setFaceOverlayEnabled(false);
    await service.setFaceVisibilityEnabled(false);

    final settings = await service.load();

    expect(settings.faceOverlayEnabled, isFalse);
    expect(settings.faceVisibilityEnabled, isFalse);
  });

  test('keeps each preference independent', () async {
    final service = CaptureSettingsService();
    await service.setFaceOverlayEnabled(false);

    final settings = await service.load();

    expect(settings.faceOverlayEnabled, isFalse);
    expect(settings.faceVisibilityEnabled, isTrue);
  });

  test('persists the face and QR camera choices', () async {
    final service = CaptureSettingsService();
    await service.setFaceCameraLens(CaptureSettings.cameraFront);
    await service.setQrCameraFacing(CaptureSettings.cameraBack);

    final settings = await service.load();

    expect(settings.faceCameraLens, CaptureSettings.cameraFront);
    expect(settings.qrCameraFacing, CaptureSettings.cameraBack);
  });
}
