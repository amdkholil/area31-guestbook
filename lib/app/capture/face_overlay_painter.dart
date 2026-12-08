import 'package:flutter/material.dart';
import 'package:guestbook/app/capture/face_overlay_transform.dart';
import 'package:guestbook/app/capture/face_selection.dart';

class FaceOverlayPainter extends CustomPainter {
  FaceOverlayPainter({
    required this.faces,
    required this.primaryId,
    required this.imageSize,
    required this.mirrorX,
  });

  final List<FaceCandidate> faces;
  final int? primaryId;
  final Size imageSize;
  final bool mirrorX;

  @override
  void paint(Canvas canvas, Size size) {
    if (imageSize.width <= 0 || imageSize.height <= 0) return;

    final transform = FaceOverlayTransform(
      imageSize: imageSize,
      viewSize: size,
      mirrorX: mirrorX,
    );

    final ordered = [...faces]..sort((a, b) {
        if (a.id == primaryId) return 1;
        if (b.id == primaryId) return -1;
        return a.area.compareTo(b.area);
      });

    for (final face in ordered) {
      final rect = transform.transform(face.bounds);
      if (rect.isEmpty) continue;
      final isPrimary = face.id == primaryId;
      _drawBox(canvas, rect, isPrimary);
    }
  }

  void _drawBox(Canvas canvas, Rect rect, bool isPrimary) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = isPrimary ? 4 : 2
      ..color = isPrimary ? Colors.amber : Colors.white70;
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(14)), paint);
  }

  @override
  bool shouldRepaint(covariant FaceOverlayPainter oldDelegate) {
    return oldDelegate.faces != faces ||
        oldDelegate.primaryId != primaryId ||
        oldDelegate.imageSize != imageSize ||
        oldDelegate.mirrorX != mirrorX;
  }
}
