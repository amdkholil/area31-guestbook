import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:guestbook/app/capture/face_selection.dart';

const _imageSize = Size(1000, 1000);

FaceCandidate _face(int id, double size, {double left = 0, double top = 0}) {
  return FaceCandidate(
    id: id,
    bounds: Rect.fromLTWH(left, top, size, size),
  );
}

void main() {
  group('FaceSelectionController', () {
    test('filters faces below the minimum width ratio', () {
      final controller = FaceSelectionController(minWidthRatio: 0.1);
      final faces = [_face(1, 99), _face(2, 100)];

      final valid = controller.validFaces(faces, _imageSize);

      expect(valid.map((face) => face.id), [2]);
    });

    test('returns no primary when there are no valid faces', () {
      final controller = FaceSelectionController();
      final result = controller.update(
        faces: [_face(1, 20)],
        imageSize: _imageSize,
        now: DateTime(2026),
      );

      expect(result.primary, isNull);
      expect(result.state.primaryId, isNull);
    });

    test('selects the only valid face as primary', () {
      final controller = FaceSelectionController();
      final result = controller.update(
        faces: [_face(1, 200)],
        imageSize: _imageSize,
        now: DateTime(2026),
      );

      expect(result.primary?.id, 1);
      expect(result.state.primaryId, 1);
    });

    test('selects the largest face as primary', () {
      final controller = FaceSelectionController();
      final result = controller.update(
        faces: [_face(1, 200), _face(2, 300)],
        imageSize: _imageSize,
        now: DateTime(2026),
      );

      expect(result.primary?.id, 2);
    });

    test('keeps the current primary until another face is larger long enough',
        () {
      final controller = FaceSelectionController();
      final start = DateTime(2026);

      final initial = controller.update(
        faces: [_face(1, 300), _face(2, 100)],
        imageSize: _imageSize,
        now: start,
      );
      expect(initial.primary?.id, 1);

      final brief = controller.update(
        faces: [_face(1, 100), _face(2, 300)],
        imageSize: _imageSize,
        now: start.add(const Duration(milliseconds: 100)),
      );
      expect(brief.primary?.id, 1);
      expect(brief.state.candidateId, 2);

      final stillBrief = controller.update(
        faces: [_face(1, 100), _face(2, 300)],
        imageSize: _imageSize,
        now: start.add(const Duration(milliseconds: 400)),
      );
      expect(stillBrief.primary?.id, 1);

      final switched = controller.update(
        faces: [_face(1, 100), _face(2, 300)],
        imageSize: _imageSize,
        now: start.add(const Duration(milliseconds: 700)),
      );
      expect(switched.primary?.id, 2);
    });

    test('switches immediately when the primary face disappears', () {
      final controller = FaceSelectionController();
      final start = DateTime(2026);

      controller.update(
        faces: [_face(1, 300), _face(2, 100)],
        imageSize: _imageSize,
        now: start,
      );
      final result = controller.update(
        faces: [_face(2, 100)],
        imageSize: _imageSize,
        now: start.add(const Duration(milliseconds: 100)),
      );

      expect(result.primary?.id, 2);
    });

    test('resets the candidate timer when another face becomes largest', () {
      final controller = FaceSelectionController();
      final start = DateTime(2026);

      controller.update(
        faces: [_face(1, 300), _face(2, 100), _face(3, 100)],
        imageSize: _imageSize,
        now: start,
      );
      controller.update(
        faces: [_face(1, 100), _face(2, 300), _face(3, 100)],
        imageSize: _imageSize,
        now: start.add(const Duration(milliseconds: 300)),
      );

      final afterCandidateChange = controller.update(
        faces: [_face(1, 100), _face(2, 100), _face(3, 300)],
        imageSize: _imageSize,
        now: start.add(const Duration(milliseconds: 400)),
      );
      expect(afterCandidateChange.primary?.id, 1);
      expect(afterCandidateChange.state.candidateId, 3);

      final beforeDelay = controller.update(
        faces: [_face(1, 100), _face(2, 100), _face(3, 300)],
        imageSize: _imageSize,
        now: start.add(const Duration(milliseconds: 800)),
      );
      expect(beforeDelay.primary?.id, 1);

      final afterDelay = controller.update(
        faces: [_face(1, 100), _face(2, 100), _face(3, 300)],
        imageSize: _imageSize,
        now: start.add(const Duration(milliseconds: 901)),
      );
      expect(afterDelay.primary?.id, 3);
    });

    test('clears the candidate when the primary is largest again', () {
      final controller = FaceSelectionController();
      final start = DateTime(2026);

      controller.update(
        faces: [_face(1, 300), _face(2, 100)],
        imageSize: _imageSize,
        now: start,
      );
      controller.update(
        faces: [_face(1, 100), _face(2, 300)],
        imageSize: _imageSize,
        now: start.add(const Duration(milliseconds: 100)),
      );

      final result = controller.update(
        faces: [_face(1, 300), _face(2, 100)],
        imageSize: _imageSize,
        now: start.add(const Duration(milliseconds: 200)),
      );

      expect(result.primary?.id, 1);
      expect(result.state.candidateId, isNull);
      expect(result.state.candidateSince, isNull);
    });
  });
}
