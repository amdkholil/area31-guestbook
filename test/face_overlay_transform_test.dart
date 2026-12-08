import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:guestbook/app/capture/face_overlay_transform.dart';

void main() {
  group('FaceOverlayTransform', () {
    test('maps a box with a matching aspect ratio', () {
      const transform = FaceOverlayTransform(
        imageSize: Size(1000, 1000),
        viewSize: Size(500, 500),
      );

      final rect = transform.transform(const Rect.fromLTWH(100, 200, 300, 100));

      expect(transform.scale, 0.5);
      expect(rect, const Rect.fromLTWH(50, 100, 150, 50));
    });

    test('uses cover scaling and centering for a wider image', () {
      const transform = FaceOverlayTransform(
        imageSize: Size(1000, 500),
        viewSize: Size(500, 500),
      );

      final rect = transform.transform(const Rect.fromLTWH(100, 0, 200, 100));

      expect(transform.scale, 1);
      expect(rect, const Rect.fromLTWH(-150, 0, 200, 100));
    });

    test('mirrors the box on the x axis when requested', () {
      const transform = FaceOverlayTransform(
        imageSize: Size(1000, 1000),
        viewSize: Size(500, 500),
        mirrorX: true,
      );

      final rect = transform.transform(const Rect.fromLTWH(100, 200, 300, 100));

      expect(rect, const Rect.fromLTRB(300, 100, 450, 150));
    });

    test('returns an empty rect for an invalid image size', () {
      const transform = FaceOverlayTransform(
        imageSize: Size.zero,
        viewSize: Size(500, 500),
      );

      expect(transform.scale, 0);
      expect(transform.transform(const Rect.fromLTWH(0, 0, 10, 10)), Rect.zero);
    });
  });
}
