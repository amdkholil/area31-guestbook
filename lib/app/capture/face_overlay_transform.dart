import 'dart:math' as math;
import 'dart:ui';

/// Maps ML Kit coordinates (relative to the upright camera image) into the
/// preview widget using a "cover" fit.
class FaceOverlayTransform {
  const FaceOverlayTransform({
    required this.imageSize,
    required this.viewSize,
    this.mirrorX = false,
  });

  final Size imageSize;
  final Size viewSize;
  final bool mirrorX;

  double get scale {
    if (imageSize.width <= 0 || imageSize.height <= 0) return 0;
    return math.max(
        viewSize.width / imageSize.width, viewSize.height / imageSize.height);
  }

  Offset get offset {
    final currentScale = scale;
    return Offset(
      (viewSize.width - imageSize.width * currentScale) / 2,
      (viewSize.height - imageSize.height * currentScale) / 2,
    );
  }

  Rect transform(Rect box) {
    final currentScale = scale;
    if (currentScale <= 0) return Rect.zero;

    final dx = offset.dx;
    final dy = offset.dy;
    final rect = Rect.fromLTWH(
      box.left * currentScale + dx,
      box.top * currentScale + dy,
      box.width * currentScale,
      box.height * currentScale,
    );

    if (!mirrorX) return rect;
    return Rect.fromLTRB(
      viewSize.width - rect.right,
      rect.top,
      viewSize.width - rect.left,
      rect.bottom,
    );
  }
}
