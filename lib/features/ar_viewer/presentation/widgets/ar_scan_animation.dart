import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../../../core/theme/app_colors.dart';

/// Shown while scanning for surfaces — animated grid that sweeps the floor.
class ARScanAnimation extends StatefulWidget {
  const ARScanAnimation({super.key});

  @override
  State<ARScanAnimation> createState() => _ARScanAnimationState();
}

class _ARScanAnimationState extends State<ARScanAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _sweep;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _sweep = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _sweep,
      builder: (_, __) => CustomPaint(
        painter: _ScanPainter(progress: _sweep.value),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _ScanPainter extends CustomPainter {
  final double progress;
  const _ScanPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final cx = w / 2;

    // Perspective grid on bottom 40% of screen
    final gridTop = h * 0.60;
    final linePaint = Paint()
      ..strokeWidth = 0.6
      ..style = PaintingStyle.stroke;

    // Horizontal lines (converge to horizon)
    for (int i = 0; i <= 8; i++) {
      final t = i / 8.0;
      final y = gridTop + (h - gridTop) * t;
      final spread = w * 0.5 * t;
      canvas.drawLine(
        Offset(cx - spread, y),
        Offset(cx + spread, y),
        linePaint
          ..color =
              AppColors.bronze.withOpacity(0.08 + t * 0.18),
      );
    }

    // Vertical lines (vanish to center)
    for (int i = -5; i <= 5; i++) {
      canvas.drawLine(
        Offset(cx + i * (w * 0.10), h),
        Offset(cx + i * (w * 0.02), gridTop),
        linePaint
          ..color = AppColors.bronze.withOpacity(0.10),
      );
    }

    // Animated sweep highlight
    final sweepY =
        gridTop + (h - gridTop) * ((math.sin(progress * math.pi * 2) * 0.5 + 0.5));
    final spreadAtSweep =
        w * 0.5 * ((sweepY - gridTop) / (h - gridTop)).clamp(0.0, 1.0);
    canvas.drawLine(
      Offset(cx - spreadAtSweep, sweepY),
      Offset(cx + spreadAtSweep, sweepY),
      Paint()
        ..color = AppColors.bronzeLight.withOpacity(0.55)
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );

    // Scan dot grid
    for (int i = -4; i <= 4; i++) {
      for (int j = 1; j <= 5; j++) {
        final t = j / 6.0;
        final x = cx + i * (w * 0.10) * t;
        final y = gridTop + (h - gridTop) * t;
        final opacity = (0.15 + t * 0.3) *
            (1 - (y - sweepY).abs() / (h * 0.3)).clamp(0.0, 1.0);
        canvas.drawCircle(
          Offset(x, y),
          2.0,
          Paint()..color = AppColors.bronze.withOpacity(opacity),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ScanPainter old) =>
      old.progress != progress;
}
