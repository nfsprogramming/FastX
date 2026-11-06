import 'package:flutter/material.dart';

import '../theme.dart';

class FastXLogo extends StatelessWidget {
  final double size;
  final Color? color;
  final bool animate;

  const FastXLogo({
    super.key,
    this.size = 48.0,
    this.color,
    this.animate = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _FastXLogoPainter(
          color: color ?? FastXTheme.accentBlue,
          animateProgress: animate ? 1.0 : 1.0,
        ),
      ),
    );
  }
}

class _FastXLogoPainter extends CustomPainter {
  final Color color;
  final double animateProgress;

  _FastXLogoPainter({required this.color, required this.animateProgress});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Back stroke ( \ )
    final strokePaintBack = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.22
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(
        colors: [color.withValues(alpha: 0.3), color.withValues(alpha: 0.9)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    // 2. Front stroke ( / )
    final strokePaintFront = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.22
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(
        colors: [color, Colors.white],
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    // 3. Glowing Shadow
    final shadowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.22
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: 0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);

    // Draw Back Stroke
    canvas.drawLine(
      Offset(w * 0.4, h * 0.15),
      Offset(w * 0.85, h * 0.85),
      shadowPaint,
    );
    canvas.drawLine(
      Offset(w * 0.4, h * 0.15),
      Offset(w * 0.85, h * 0.85),
      strokePaintBack,
    );

    // Draw Front Stroke
    canvas.drawLine(
      Offset(w * 0.4, h * 0.85),
      Offset(w * 0.85, h * 0.15),
      shadowPaint,
    );
    canvas.drawLine(
      Offset(w * 0.4, h * 0.85),
      Offset(w * 0.85, h * 0.15),
      strokePaintFront,
    );

    // 4. Speed Trails (Fast motion lines)
    final trailPaintMain = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.16
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: 0.8);

    final trailPaintSecondary = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.14
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: 0.4);

    // Middle trail
    canvas.drawLine(
      Offset(w * 0.05, h * 0.5),
      Offset(w * 0.28, h * 0.5),
      trailPaintMain,
    );

    // Top trail
    canvas.drawLine(
      Offset(w * 0.15, h * 0.25),
      Offset(w * 0.32, h * 0.25),
      trailPaintSecondary,
    );

    // Bottom trail
    canvas.drawLine(
      Offset(w * 0.15, h * 0.75),
      Offset(w * 0.32, h * 0.75),
      trailPaintSecondary,
    );
  }

  @override
  bool shouldRepaint(covariant _FastXLogoPainter oldDelegate) {
    return color != oldDelegate.color ||
        animateProgress != oldDelegate.animateProgress;
  }
}
