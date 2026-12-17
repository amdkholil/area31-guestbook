import 'package:flutter/material.dart';

/// Shared ambient background for the kiosk UI.
///
/// Layers a deep green-black gradient with soft gold/olive glows, a faint
/// grid, decorative arcs, and a vignette so foreground cards stay readable.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF050806),
                Color(0xFF0A120C),
                Color(0xFF101B13),
              ],
              stops: [0.0, 0.5, 1.0],
            ),
          ),
        ),
        const IgnorePointer(
          child: RepaintBoundary(
            child: CustomPaint(painter: _AppBackgroundPainter()),
          ),
        ),
        if (child != null) child!,
      ],
    );
  }
}

class _AppBackgroundPainter extends CustomPainter {
  const _AppBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final maxSide = w > h ? w : h;

    // Soft gold ambient glow, top-left.
    _paintGlow(
      canvas,
      Offset(w * 0.10, h * 0.0),
      maxSide * 0.78,
      [
        const Color(0xFFD6D25A).withValues(alpha: 0.30),
        const Color(0xFFC9C94F).withValues(alpha: 0.12),
        Colors.transparent,
      ],
      const [0.0, 0.42, 1.0],
    );

    // Olive-gold glow, lower-right.
    _paintGlow(
      canvas,
      Offset(w * 0.98, h * 0.95),
      maxSide * 0.72,
      [
        const Color(0xFFB4C447).withValues(alpha: 0.24),
        const Color(0xFF8FA63C).withValues(alpha: 0.09),
        Colors.transparent,
      ],
      const [0.0, 0.48, 1.0],
    );

    // Cool-green glow, top-right and bottom-left.
    _paintGlow(
      canvas,
      Offset(w * 0.88, h * 0.0),
      maxSide * 0.55,
      [
        const Color(0xFF4E7D45).withValues(alpha: 0.20),
        Colors.transparent,
      ],
      const [0.0, 1.0],
    );

    _paintGlow(
      canvas,
      Offset(w * 0.02, h * 1.0),
      maxSide * 0.60,
      [
        const Color(0xFF2E5A3A).withValues(alpha: 0.16),
        Colors.transparent,
      ],
      const [0.0, 1.0],
    );

    // Fine grid for depth.
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1;
    const spacing = 56.0;
    for (double x = 0; x <= w; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), gridPaint);
    }
    for (double y = 0; y <= h; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(w, y), gridPaint);
    }

    // Decorative concentric arcs, bottom-right and top-left.
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = const Color(0xFFC9C94F).withValues(alpha: 0.16);
    final bottomRight = Offset(w * 1.02, h * 1.04);
    for (final r in [maxSide * 0.30, maxSide * 0.42, maxSide * 0.56]) {
      canvas.drawCircle(bottomRight, r, arcPaint);
    }

    final softArcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = const Color(0xFFC9C94F).withValues(alpha: 0.12);
    final topLeft = Offset(-w * 0.02, -h * 0.04);
    for (final r in [maxSide * 0.22, maxSide * 0.34]) {
      canvas.drawCircle(topLeft, r, softArcPaint);
    }

    // Vignette to focus the content.
    final vignettePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.05),
        radius: 1.0,
        colors: [
          Colors.transparent,
          const Color(0xFF000000).withValues(alpha: 0.5),
        ],
        stops: const [0.6, 1.0],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, vignettePaint);
  }

  void _paintGlow(
    Canvas canvas,
    Offset center,
    double radius,
    List<Color> colors,
    List<double> stops,
  ) {
    final paint = Paint()
      ..shader = RadialGradient(colors: colors, stops: stops)
          .createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _AppBackgroundPainter oldDelegate) => false;
}
