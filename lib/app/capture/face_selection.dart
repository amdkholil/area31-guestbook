import 'dart:ui';

/// A detected face reduced to the data needed for selection and overlay.
class FaceCandidate {
  const FaceCandidate({
    required this.id,
    required this.bounds,
    this.yaw,
    this.pitch,
    this.roll,
  });

  final int id;
  final Rect bounds;
  final double? yaw;
  final double? pitch;
  final double? roll;

  double get area => bounds.width * bounds.height;
}

/// Tracks which face is currently treated as the primary (largest) face.
class FaceSelectionState {
  const FaceSelectionState({
    this.primaryId,
    this.candidateId,
    this.candidateSince,
  });

  final int? primaryId;
  final int? candidateId;
  final DateTime? candidateSince;
}

class FaceSelectionResult {
  const FaceSelectionResult({
    required this.primary,
    required this.state,
  });

  final FaceCandidate? primary;
  final FaceSelectionState state;
}

/// Chooses the primary face by area, keeping the current primary stable until
/// another face has been consistently larger for [switchDelay].
class FaceSelectionController {
  FaceSelectionController({
    this.minWidthRatio = 0.1,
    this.switchDelay = const Duration(milliseconds: 500),
  });

  final double minWidthRatio;
  final Duration switchDelay;

  FaceSelectionState _state = const FaceSelectionState();

  FaceSelectionState get state => _state;

  void reset() {
    _state = const FaceSelectionState();
  }

  List<FaceCandidate> validFaces(List<FaceCandidate> faces, Size imageSize) {
    if (imageSize.width <= 0) return const [];
    return faces
        .where((face) => face.bounds.width / imageSize.width >= minWidthRatio)
        .toList();
  }

  FaceSelectionResult update({
    required List<FaceCandidate> faces,
    required Size imageSize,
    required DateTime now,
  }) {
    final valid = validFaces(faces, imageSize);
    if (valid.isEmpty) {
      _state = const FaceSelectionState();
      return FaceSelectionResult(primary: null, state: _state);
    }

    valid.sort((a, b) => b.area.compareTo(a.area));
    final largest = valid.first;
    final currentPrimary = _findById(valid, _state.primaryId);

    if (currentPrimary == null || largest.id == currentPrimary.id) {
      _state = FaceSelectionState(primaryId: largest.id);
      return FaceSelectionResult(primary: largest, state: _state);
    }

    if (_state.candidateId != largest.id) {
      _state = FaceSelectionState(
        primaryId: currentPrimary.id,
        candidateId: largest.id,
        candidateSince: now,
      );
      return FaceSelectionResult(primary: currentPrimary, state: _state);
    }

    final candidateSince = _state.candidateSince;
    if (candidateSince != null &&
        now.difference(candidateSince) >= switchDelay) {
      _state = FaceSelectionState(primaryId: largest.id);
      return FaceSelectionResult(primary: largest, state: _state);
    }

    _state = FaceSelectionState(
      primaryId: currentPrimary.id,
      candidateId: largest.id,
      candidateSince: candidateSince,
    );
    return FaceSelectionResult(primary: currentPrimary, state: _state);
  }

  FaceCandidate? _findById(List<FaceCandidate> faces, int? id) {
    if (id == null) return null;
    for (final face in faces) {
      if (face.id == id) return face;
    }
    return null;
  }
}
