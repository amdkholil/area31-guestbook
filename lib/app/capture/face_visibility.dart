import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:guestbook/app/capture/face_selection.dart';

enum FaceVisibilityIssue {
  cropped,
  tooFar,
  turned,
  pitched,
  tilted,
}

class FaceVisibilityResult {
  const FaceVisibilityResult(this.issues);

  final List<FaceVisibilityIssue> issues;

  bool get isFull => issues.isEmpty;

  @override
  bool operator ==(Object other) {
    return other is FaceVisibilityResult && listEquals(other.issues, issues);
  }

  @override
  int get hashCode => Object.hashAll(issues);
}

class FaceVisibilityEvaluator {
  const FaceVisibilityEvaluator({
    this.marginRatio = 0.04,
    this.minWidthRatio = 0.20,
    this.maxYaw = 25,
    this.maxPitch = 20,
    this.maxRoll = 20,
  });

  final double marginRatio;
  final double minWidthRatio;
  final double maxYaw;
  final double maxPitch;
  final double maxRoll;

  FaceVisibilityResult evaluate(FaceCandidate face, Size imageSize) {
    if (imageSize.width <= 0 || imageSize.height <= 0) {
      return const FaceVisibilityResult([]);
    }

    final issues = <FaceVisibilityIssue>[];
    final bounds = face.bounds;
    final marginX = imageSize.width * marginRatio;
    final marginY = imageSize.height * marginRatio;

    if (bounds.left < marginX ||
        bounds.top < marginY ||
        bounds.right > imageSize.width - marginX ||
        bounds.bottom > imageSize.height - marginY) {
      issues.add(FaceVisibilityIssue.cropped);
    }

    if (bounds.width / imageSize.width < minWidthRatio) {
      issues.add(FaceVisibilityIssue.tooFar);
    }

    if ((face.yaw?.abs() ?? 0) > maxYaw) {
      issues.add(FaceVisibilityIssue.turned);
    }
    if ((face.pitch?.abs() ?? 0) > maxPitch) {
      issues.add(FaceVisibilityIssue.pitched);
    }
    if ((face.roll?.abs() ?? 0) > maxRoll) {
      issues.add(FaceVisibilityIssue.tilted);
    }

    return FaceVisibilityResult(List.unmodifiable(issues));
  }
}

class FaceVisibilityController {
  FaceVisibilityController({
    this.switchDelay = const Duration(milliseconds: 500),
  });

  final Duration switchDelay;

  FaceVisibilityResult _current = const FaceVisibilityResult([]);
  FaceVisibilityResult? _candidate;
  DateTime? _candidateSince;
  bool _hasCurrent = false;

  FaceVisibilityResult get current => _current;

  FaceVisibilityResult update(FaceVisibilityResult next, DateTime now) {
    if (!_hasCurrent) {
      _current = next;
      _hasCurrent = true;
      _candidate = null;
      _candidateSince = null;
      return _current;
    }

    if (next == _current) {
      _candidate = null;
      _candidateSince = null;
      return _current;
    }

    if (_candidate == null || _candidate != next) {
      _candidate = next;
      _candidateSince = now;
      return _current;
    }

    final since = _candidateSince;
    if (since != null && now.difference(since) >= switchDelay) {
      _current = next;
      _candidate = null;
      _candidateSince = null;
    }

    return _current;
  }

  void reset() {
    _current = const FaceVisibilityResult([]);
    _candidate = null;
    _candidateSince = null;
    _hasCurrent = false;
  }
}
