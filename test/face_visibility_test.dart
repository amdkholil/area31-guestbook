import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:guestbook/app/capture/face_selection.dart';
import 'package:guestbook/app/capture/face_visibility.dart';

const _imageSize = Size(1000, 1000);

FaceCandidate _face({
  Rect? bounds,
  double? yaw,
  double? pitch,
  double? roll,
}) {
  return FaceCandidate(
    id: 1,
    bounds: bounds ?? const Rect.fromLTWH(350, 250, 300, 300),
    yaw: yaw,
    pitch: pitch,
    roll: roll,
  );
}

void main() {
  group('FaceVisibilityEvaluator', () {
    test('returns full for a centered frontal face', () {
      const evaluator = FaceVisibilityEvaluator();

      final result =
          evaluator.evaluate(_face(yaw: 0, pitch: 0, roll: 0), _imageSize);

      expect(result.isFull, isTrue);
      expect(result.issues, isEmpty);
    });

    test('detects a face crossing the safe margin', () {
      const evaluator = FaceVisibilityEvaluator();

      final result = evaluator.evaluate(
        _face(bounds: const Rect.fromLTWH(10, 250, 300, 300)),
        _imageSize,
      );

      expect(result.issues, contains(FaceVisibilityIssue.cropped));
    });

    test('detects a face that is too far away', () {
      const evaluator = FaceVisibilityEvaluator();

      final result = evaluator.evaluate(
        _face(bounds: const Rect.fromLTWH(400, 400, 150, 150)),
        _imageSize,
      );

      expect(result.issues, contains(FaceVisibilityIssue.tooFar));
      expect(result.issues, isNot(contains(FaceVisibilityIssue.cropped)));
    });

    test('detects yaw in both directions', () {
      const evaluator = FaceVisibilityEvaluator();

      expect(
        evaluator.evaluate(_face(yaw: 26), _imageSize).issues,
        contains(FaceVisibilityIssue.turned),
      );
      expect(
        evaluator.evaluate(_face(yaw: -26), _imageSize).issues,
        contains(FaceVisibilityIssue.turned),
      );
    });

    test('detects pitch', () {
      const evaluator = FaceVisibilityEvaluator();

      final result = evaluator.evaluate(_face(pitch: 21), _imageSize);

      expect(result.issues, contains(FaceVisibilityIssue.pitched));
    });

    test('detects roll', () {
      const evaluator = FaceVisibilityEvaluator();

      final result = evaluator.evaluate(_face(roll: 21), _imageSize);

      expect(result.issues, contains(FaceVisibilityIssue.tilted));
    });

    test('reports multiple issues at once', () {
      const evaluator = FaceVisibilityEvaluator();

      final result = evaluator.evaluate(
        _face(
          bounds: const Rect.fromLTWH(400, 400, 150, 150),
          yaw: 30,
          roll: 30,
        ),
        _imageSize,
      );

      expect(
        result.issues,
        containsAll([
          FaceVisibilityIssue.tooFar,
          FaceVisibilityIssue.turned,
          FaceVisibilityIssue.tilted,
        ]),
      );
    });

    test('returns full for an invalid image size', () {
      const evaluator = FaceVisibilityEvaluator();

      final result = evaluator.evaluate(_face(yaw: 40), Size.zero);

      expect(result.isFull, isTrue);
    });
  });

  group('FaceVisibilityController', () {
    const partial = FaceVisibilityResult([FaceVisibilityIssue.turned]);
    const full = FaceVisibilityResult([]);

    test('shows the first result immediately', () {
      final controller = FaceVisibilityController();
      final start = DateTime(2026);

      final result = controller.update(partial, start);

      expect(result, partial);
    });

    test('keeps the current status until a new condition is stable', () {
      final controller = FaceVisibilityController();
      final start = DateTime(2026);

      controller.update(full, start);
      expect(
          controller.update(
              partial, start.add(const Duration(milliseconds: 100))),
          full);
      expect(
          controller.update(
              partial, start.add(const Duration(milliseconds: 400))),
          full);
      expect(
          controller.update(
              partial, start.add(const Duration(milliseconds: 601))),
          partial);
    });

    test('debounces the return to full visibility', () {
      final controller = FaceVisibilityController();
      final start = DateTime(2026);

      controller.update(partial, start);
      expect(
          controller.update(full, start.add(const Duration(milliseconds: 100))),
          partial);
      expect(
          controller.update(full, start.add(const Duration(milliseconds: 601))),
          full);
    });

    test('resets the candidate when the condition changes briefly', () {
      final controller = FaceVisibilityController();
      final start = DateTime(2026);

      controller.update(full, start);
      controller.update(partial, start.add(const Duration(milliseconds: 100)));
      expect(
          controller.update(full, start.add(const Duration(milliseconds: 300))),
          full);
      expect(
          controller.update(
              partial, start.add(const Duration(milliseconds: 400))),
          full);
      expect(
          controller.update(
              partial, start.add(const Duration(milliseconds: 901))),
          partial);
    });

    test('reset returns to the full state', () {
      final controller = FaceVisibilityController();
      final start = DateTime(2026);

      controller.update(partial, start);
      controller.reset();

      expect(controller.current, full);
      expect(controller.update(full, start), full);
    });
  });
}
