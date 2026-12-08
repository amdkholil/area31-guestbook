import 'package:flutter_test/flutter_test.dart';
import 'package:guestbook/app/settings/update_service.dart';

Map<String, dynamic> _asset(String name) => {
      'name': name,
      'browser_download_url': 'https://example.com/$name',
    };

void main() {
  group('UpdateService.selectApkAsset', () {
    final assets = [
      _asset('area31-guestbook-v1.2.0+1-armeabi-v7a.apk'),
      _asset('area31-guestbook-v1.2.0+1-arm64-v8a.apk'),
      _asset('checksums.txt'),
    ];

    test('prefers the arm64 asset on a 64-bit device', () {
      final apk = UpdateService.selectApkAsset(
        assets,
        ['arm64-v8a', 'armeabi-v7a', 'armeabi'],
      );

      expect(apk?['name'], 'area31-guestbook-v1.2.0+1-arm64-v8a.apk');
    });

    test('uses the 32-bit asset when arm64 is not supported', () {
      final apk = UpdateService.selectApkAsset(
        assets,
        ['armeabi-v7a', 'armeabi'],
      );

      expect(apk?['name'], 'area31-guestbook-v1.2.0+1-armeabi-v7a.apk');
    });

    test('matches the exact ABI token instead of a prefix', () {
      final apk = UpdateService.selectApkAsset(
        [
          _asset('area31-guestbook-v1.2.0+1-x86.apk'),
          _asset('area31-guestbook-v1.2.0+1-x86_64.apk'),
        ],
        ['x86_64'],
      );

      expect(apk?['name'], 'area31-guestbook-v1.2.0+1-x86_64.apk');
    });

    test('falls back to a universal asset', () {
      final apk = UpdateService.selectApkAsset(
        [
          _asset('area31-guestbook-v1.2.0+1.apk'),
          _asset('checksums.txt'),
        ],
        ['arm64-v8a'],
      );

      expect(apk?['name'], 'area31-guestbook-v1.2.0+1.apk');
    });

    test('returns null when the release has no APK', () {
      final apk = UpdateService.selectApkAsset(
        [_asset('checksums.txt')],
        ['arm64-v8a'],
      );

      expect(apk, isNull);
    });
  });
}
