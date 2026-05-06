import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../../../core/theme/app_colors.dart';

/// Dispatches to the correct illustration based on page index
class OnboardingIllustration extends StatelessWidget {
  final int pageIndex;
  final Animation<double> animation;

  const OnboardingIllustration({
    super.key,
    required this.pageIndex,
    required this.animation,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (_, __) => CustomPaint(
        painter: switch (pageIndex) {
          0 => _ScanIllustration(t: animation.value),
          1 => _DesignIllustration(t: animation.value),
          _ => _ARIllustration(t: animation.value),
        },
        child: const SizedBox.expand(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Page 1 — Room Scan
// ─────────────────────────────────────────────────────────────────────────────
class _ScanIllustration extends CustomPainter {
  final double t;
  const _ScanIllustration({required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.48;

    // Ambient glow
    canvas.drawCircle(
      Offset(cx, cy),
      size.width * 0.42,
      Paint()
        ..shader = RadialGradient(colors: [
          AppColors.bronze.withOpacity(0.07 * t),
          Colors.transparent,
        ]).createShader(Rect.fromCircle(
            center: Offset(cx, cy), radius: size.width * 0.42)),
    );

    // Floor perspective grid
    final gridPaint = Paint()
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    for (int i = -6; i <= 6; i++) {
      canvas.drawLine(
        Offset(cx + i * 28.0, size.height * 0.98),
        Offset(cx + i * 6.0, size.height * 0.58),
        gridPaint..color = AppColors.bronze.withOpacity(0.12 * t),
      );
    }
    for (int j = 0; j <= 5; j++) {
      final y = size.height * (0.58 + j * 0.08);
      final spread = 28.0 + j * 28.0;
      canvas.drawLine(
        Offset(cx - spread, y),
        Offset(cx + spread, y),
        gridPaint
          ..color = AppColors.bronze.withOpacity((0.06 + j * 0.03) * t),
      );
    }

    // Phone body
    final phoneRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy - 10), width: 90, height: 160),
      const Radius.circular(16),
    );
    canvas.drawRRect(phoneRect, Paint()..color = AppColors.inkMid);
    canvas.drawRRect(
      phoneRect,
      Paint()
        ..color = AppColors.surfaceBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Phone screen
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy - 10), width: 76, height: 144),
        const Radius.circular(10),
      ),
      Paint()..color = AppColors.surface,
    );

    // Animated scan beam
    final beamY =
        cy - 72 + 144 * ((math.sin(t * math.pi * 2) * 0.5 + 0.5));
    // Glow
    canvas.drawLine(
      Offset(cx - 38, beamY),
      Offset(cx + 38, beamY),
      Paint()
        ..color = AppColors.bronze.withOpacity(0.25)
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
    // Core line
    canvas.drawLine(
      Offset(cx - 38, beamY),
      Offset(cx + 38, beamY),
      Paint()
        ..color = AppColors.bronzeLight.withOpacity(0.85)
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );

    // Corner scan brackets
    final corners = [
      Offset(cx - 32, cy - 66),
      Offset(cx + 32, cy - 66),
      Offset(cx - 32, cy + 46),
      Offset(cx + 32, cy + 46),
    ];
    final dirs = [
      [1, 1],
      [-1, 1],
      [1, -1],
      [-1, -1],
    ];
    final bracketPaint = Paint()
      ..color = AppColors.bronze.withOpacity(0.8 * t)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.square
      ..style = PaintingStyle.stroke;
    for (int i = 0; i < 4; i++) {
      final o = corners[i];
      final dx = dirs[i][0] * 10.0;
      final dy = dirs[i][1] * 10.0;
      canvas.drawLine(o, Offset(o.dx + dx, o.dy), bracketPaint);
      canvas.drawLine(o, Offset(o.dx, o.dy + dy), bracketPaint);
    }

    // Measurement dots
    final dots = [
      Offset(cx - 70, cy - 40),
      Offset(cx + 72, cy - 20),
      Offset(cx - 68, cy + 30),
      Offset(cx + 65, cy + 50),
    ];
    for (final d in dots) {
      canvas.drawCircle(
          d, 3, Paint()..color = AppColors.bronze.withOpacity(0.5 * t));
    }
  }

  @override
  bool shouldRepaint(covariant _ScanIllustration old) => old.t != t;
}

// ─────────────────────────────────────────────────────────────────────────────
// Page 2 — AI Design
// ─────────────────────────────────────────────────────────────────────────────
class _CardDef {
  final Offset center;
  final double width;
  final double height;
  final double rotation;
  final double opacity;

  const _CardDef({
    required this.center,
    required this.width,
    required this.height,
    required this.rotation,
    required this.opacity,
  });
}

class _DesignIllustration extends CustomPainter {
  final double t;
  const _DesignIllustration({required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.46;

    final cardDefs = [
      _CardDef(
        center: Offset(cx - 88, cy + 12),
        width: 110,
        height: 150,
        rotation: -0.12,
        opacity: 0.55,
      ),
      _CardDef(
        center: Offset(cx, cy - 10),
        width: 126,
        height: 170,
        rotation: 0.0,
        opacity: 1.0,
      ),
      _CardDef(
        center: Offset(cx + 90, cy + 12),
        width: 110,
        height: 150,
        rotation: 0.12,
        opacity: 0.55,
      ),
    ];

    for (int i = 0; i < cardDefs.length; i++) {
      final card = cardDefs[i];
      final float = math.sin(t * math.pi * 2 + i * 1.0) * 4.0;
      // Scale factor relative to center card width (126)
      final sf = card.width / 126.0;

      canvas.save();
      canvas.translate(card.center.dx, card.center.dy + float);
      canvas.rotate(card.rotation);

      // Shadow
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: const Offset(2, 6),
              width: card.width,
              height: card.height),
          const Radius.circular(12),
        ),
        Paint()..color = Colors.black.withOpacity(0.3 * card.opacity),
      );

      // Card body — FIX: use withOpacity on color, not ..opacity on Paint
      final bodyColor = i == 1
          ? AppColors.surfaceElevated.withOpacity(card.opacity)
          : AppColors.inkLight.withOpacity(card.opacity);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset.zero, width: card.width, height: card.height),
          const Radius.circular(12),
        ),
        Paint()..color = bodyColor,
      );

      // Card border
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset.zero, width: card.width, height: card.height),
          const Radius.circular(12),
        ),
        Paint()
          ..color = i == 1
              ? AppColors.bronze.withOpacity(0.5)
              : AppColors.surfaceBorder.withOpacity(0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = i == 1 ? 1.5 : 0.8,
      );

      // Mini sofa silhouette
      _drawMiniSofa(canvas, sf, card.opacity, i == 1);

      // "Selected" chip on center card
      if (i == 1) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset(0, card.height / 2 - 18),
                width: 72,
                height: 20),
            const Radius.circular(10),
          ),
          Paint()..color = AppColors.bronze,
        );
      }

      canvas.restore();
    }

    // Sparkle particles — sf not needed here, pass fixed size
    final sparkles = [
      Offset(cx - 30, cy - 100),
      Offset(cx + 55, cy - 90),
      Offset(cx - 55, cy + 80),
      Offset(cx + 20, cy + 90),
    ];
    for (int i = 0; i < sparkles.length; i++) {
      final pulse = math.sin(t * math.pi * 2 + i * 0.8) * 0.5 + 0.5;
      _drawSparkle(canvas, sparkles[i], 5.0, pulse * 0.7);
    }
  }

  void _drawMiniSofa(
      Canvas canvas, double sf, double opacity, bool highlight) {
    // Base
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-38 * sf, -10 * sf, 76 * sf, 26 * sf),
        const Radius.circular(4),
      ),
      Paint()
        ..color = (highlight ? AppColors.inkMid : AppColors.surface)
            .withOpacity(opacity),
    );
    // Back
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-38 * sf, -34 * sf, 76 * sf, 26 * sf),
        const Radius.circular(4),
      ),
      Paint()
        ..color = (highlight ? AppColors.surface : AppColors.inkLight)
            .withOpacity(opacity),
    );
    // Legs
    canvas.drawLine(
      Offset(-28 * sf, 16 * sf),
      Offset(-28 * sf, 26 * sf),
      Paint()
        ..color = AppColors.bronzeDark.withOpacity(0.5 * opacity)
        ..strokeWidth = 2 * sf
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
    canvas.drawLine(
      Offset(28 * sf, 16 * sf),
      Offset(28 * sf, 26 * sf),
      Paint()
        ..color = AppColors.bronzeDark.withOpacity(0.5 * opacity)
        ..strokeWidth = 2 * sf
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
  }

  void _drawSparkle(
      Canvas canvas, Offset center, double size, double opacity) {
    final paint = Paint()
      ..color = AppColors.bronzeLight.withOpacity(opacity)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (int i = 0; i < 4; i++) {
      final angle = i * math.pi / 2;
      canvas.drawLine(
        center + Offset(math.cos(angle) * 2, math.sin(angle) * 2),
        center + Offset(math.cos(angle) * size, math.sin(angle) * size),
        paint,
      );
    }
    canvas.drawCircle(
        center, 1.5, Paint()..color = AppColors.bronzeLight.withOpacity(opacity));
  }

  @override
  bool shouldRepaint(covariant _DesignIllustration old) => old.t != t;
}

// ─────────────────────────────────────────────────────────────────────────────
// Page 3 — AR Placement
// ─────────────────────────────────────────────────────────────────────────────
class _ARIllustration extends CustomPainter {
  final double t;
  const _ARIllustration({required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.5;

    // Left wall
    canvas.drawPath(
      Path()
        ..moveTo(cx - 110, cy - 80)
        ..lineTo(cx, cy - 50)
        ..lineTo(cx, cy + 80)
        ..lineTo(cx - 110, cy + 100)
        ..close(),
      Paint()..color = AppColors.inkLight,
    );

    // Right wall
    canvas.drawPath(
      Path()
        ..moveTo(cx, cy - 50)
        ..lineTo(cx + 110, cy - 80)
        ..lineTo(cx + 110, cy + 100)
        ..lineTo(cx, cy + 80)
        ..close(),
      Paint()..color = AppColors.inkMid,
    );

    // Floor
    canvas.drawPath(
      Path()
        ..moveTo(cx - 110, cy + 100)
        ..lineTo(cx, cy + 80)
        ..lineTo(cx + 110, cy + 100)
        ..lineTo(cx + 110, cy + 145)
        ..lineTo(cx - 110, cy + 145)
        ..close(),
      Paint()..color = AppColors.surface,
    );

    // Corner seam
    canvas.drawLine(
      Offset(cx, cy - 50),
      Offset(cx, cy + 80),
      Paint()
        ..color = AppColors.surfaceBorder.withOpacity(0.6)
        ..strokeWidth = 1,
    );

    // Floating sofa with levitate
    final float = math.sin(t * math.pi * 2) * 5.0;
    canvas.save();
    canvas.translate(cx - 10, cy + 20 + float);

    // Floor shadow under sofa
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, 55 - float * 0.5),
        width: 90,
        height: 12,
      ),
      Paint()..color = Colors.black.withOpacity(0.25),
    );

    _drawARSofa(canvas);
    canvas.restore();

    // AR corner brackets
    final bracketPaint = Paint()
      ..color = AppColors.bronzeLight.withOpacity(0.85)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final bracketsPos = [
      [cx - 108, cy - 78],
      [cx + 108, cy - 78],
      [cx - 108, cy + 143],
      [cx + 108, cy + 143],
    ];
    final brackDirs = [
      [1, 1],
      [-1, 1],
      [1, -1],
      [-1, -1],
    ];
    for (int i = 0; i < 4; i++) {
      final ox = bracketsPos[i][0];
      final oy = bracketsPos[i][1];
      final dx = brackDirs[i][0] * 14.0;
      final dy = brackDirs[i][1] * 14.0;
      canvas.drawLine(Offset(ox, oy), Offset(ox + dx, oy), bracketPaint);
      canvas.drawLine(Offset(ox, oy), Offset(ox, oy + dy), bracketPaint);
    }

    // "Livora AR" chip
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(cx, cy - 62), width: 78, height: 20),
        const Radius.circular(10),
      ),
      Paint()..color = AppColors.bronze.withOpacity(0.9),
    );
  }

  void _drawARSofa(Canvas canvas) {
    // Base
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-44, 4, 88, 24),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFF3D2E1E),
    );
    // Back
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-44, -18, 88, 24),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFF332416),
    );
    // Cushions
    for (int i = 0; i < 3; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-42 + i * 30.0, -14, 26, 18),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFF4A3828),
      );
    }
    // Legs
    final leg = Paint()
      ..color = AppColors.bronzeDark
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(-36, 28), const Offset(-36, 36), leg);
    canvas.drawLine(const Offset(36, 28), const Offset(36, 36), leg);
  }

  @override
  bool shouldRepaint(covariant _ARIllustration old) => old.t != t;
}
