import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../../../core/theme/app_colors.dart';

/// Subtle architectural grid — evokes interior floor plans
class BackgroundPatternPainter extends CustomPainter {
  const BackgroundPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = AppColors.surfaceBorder.withOpacity(0.35)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    const double cell = 48;

    for (double x = 0; x < size.width; x += cell) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }
    for (double y = 0; y < size.height; y += cell) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    final dotPaint = Paint()
      ..color = AppColors.surfaceBorder.withOpacity(0.6)
      ..style = PaintingStyle.fill;

    for (double x = 0; x < size.width; x += cell) {
      for (double y = 0; y < size.height; y += cell) {
        canvas.drawCircle(Offset(x, y), 1.2, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Top-right concentric arcs — editorial bronze flourish
class DecorativeArcPainter extends CustomPainter {
  const DecorativeArcPainter();

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < 4; i++) {
      final radius = 80.0 + (i * 36);
      canvas.drawArc(
        Rect.fromCircle(center: Offset(size.width, 0), radius: radius),
        math.pi / 2,
        math.pi / 2,
        false,
        Paint()
          ..color = AppColors.bronze.withOpacity(0.06 + i * 0.02)
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
