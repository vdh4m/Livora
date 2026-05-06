import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import '../../../../core/router/app_router.dart';
import '../../../../core/services/first_launch_service.dart';
import '../../../../injection/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import 'dart:math' as math;

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with TickerProviderStateMixin {
  // ── Controllers ───────────────────────────────────────────────────────────
  late final AnimationController _bgCtrl;       // background grid fade-in
  late final AnimationController _arcCtrl;      // rotating arc sweep
  late final AnimationController _logoCtrl;     // logo mark draw
  late final AnimationController _wordCtrl;     // wordmark reveal
  late final AnimationController _taglineCtrl;  // tagline fade
  late final AnimationController _shimmerCtrl;  // gold shimmer on wordmark
  late final AnimationController _exitCtrl;     // full screen exit

  // ── Animations ────────────────────────────────────────────────────────────
  late final Animation<double> _bgFade;
  late final Animation<double> _arcSweep;
  late final Animation<double> _arcRotate;
  late final Animation<double> _logoProgress;
  late final Animation<double> _wordReveal;
  late final Animation<double> _taglineFade;
  late final Animation<double> _shimmerPos;
  late final Animation<double> _exitFade;
  late final Animation<double> _exitScale;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _runSequence();
  }

  void _setupAnimations() {
    // Background grid
    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _bgFade = CurvedAnimation(parent: _bgCtrl, curve: Curves.easeOut);

    // Arc sweep + slow rotation
    _arcCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _arcSweep = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _arcCtrl,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOutCubic),
      ),
    );
    _arcRotate = Tween<double>(begin: -0.15, end: 0.0).animate(
      CurvedAnimation(parent: _arcCtrl, curve: Curves.easeOut),
    );

    // Logo mark path draw
    _logoCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _logoProgress = CurvedAnimation(
      parent: _logoCtrl,
      curve: Curves.easeInOutCubic,
    );

    // Wordmark letter reveal
    _wordCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _wordReveal = CurvedAnimation(
      parent: _wordCtrl,
      curve: Curves.easeOutCubic,
    );

    // Tagline fade + slide
    _taglineCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _taglineFade = CurvedAnimation(
      parent: _taglineCtrl,
      curve: Curves.easeOut,
    );

    // Shimmer sweep across wordmark
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _shimmerPos = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _shimmerCtrl, curve: Curves.easeInOut),
    );

    // Exit: scale down + fade out
    _exitCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _exitFade = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _exitCtrl, curve: Curves.easeIn),
    );
    _exitScale = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _exitCtrl, curve: Curves.easeIn),
    );
  }

  Future<void> _runSequence() async {
    await Future.delayed(const Duration(milliseconds: 100));

    // 1. Background grid fades in
    _bgCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 200));

    // 2. Arcs sweep in
    _arcCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 400));

    // 3. Logo mark draws
    _logoCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 600));

    // 4. Wordmark reveals
    _wordCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 400));

    // 5. Tagline fades in
    _taglineCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 200));

    // 6. Shimmer runs across wordmark
    _shimmerCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 1400));

    // 7. Hold for a beat
    await Future.delayed(const Duration(milliseconds: 400));

    // 8. Exit animation
    _exitCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 580));

    // 9. Decide where to navigate
    if (!mounted) return;

    // Check if user already has an active Firebase session
    final firebaseUser = sl<fb.FirebaseAuth>().currentUser;
    if (firebaseUser != null && !mounted) return;

    if (firebaseUser != null) {
      // Logged in — go straight to home, skip login entirely
      context.goNamed(AppRoutes.home);
      return;
    }

    // Not logged in — check if first launch
    final isFirst = await FirstLaunchService.isFirstLaunch();
    if (!mounted) return;
    if (isFirst) {
      context.goNamed(AppRoutes.onboarding);
    } else {
      context.goNamed(AppRoutes.login);
    }
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _arcCtrl.dispose();
    _logoCtrl.dispose();
    _wordCtrl.dispose();
    _taglineCtrl.dispose();
    _shimmerCtrl.dispose();
    _exitCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.ink,
      body: FadeTransition(
        opacity: _exitFade,
        child: ScaleTransition(
          scale: _exitScale,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // ── Animated background grid ───────────────────────────────
              FadeTransition(
                opacity: _bgFade,
                child: CustomPaint(
                  painter: _GridPainter(),
                  size: size,
                ),
              ),

              // ── Sweeping arcs (top-right + bottom-left) ────────────────
              AnimatedBuilder(
                animation: _arcCtrl,
                builder: (_, __) => CustomPaint(
                  painter: _ArcsPainter(
                    sweep: _arcSweep.value,
                    rotate: _arcRotate.value,
                  ),
                  size: size,
                ),
              ),

              // ── Center logo group ──────────────────────────────────────
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo mark
                    AnimatedBuilder(
                      animation: _logoProgress,
                      builder: (_, __) => CustomPaint(
                        size: const Size(64, 64),
                        painter: _LogoMarkPainter(
                          progress: _logoProgress.value,
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Wordmark with shimmer
                    AnimatedBuilder(
                      animation: Listenable.merge([_wordReveal, _shimmerPos]),
                      builder: (_, __) => _WordmarkWithShimmer(
                        reveal: _wordReveal.value,
                        shimmerPos: _shimmerPos.value,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Tagline
                    FadeTransition(
                      opacity: _taglineFade,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.5),
                          end: Offset.zero,
                        ).animate(_taglineCtrl),
                        child: Text(
                          'DESIGN YOUR SPACE',
                          style: AppTextStyles.labelSm.copyWith(
                            letterSpacing: 4.0,
                            fontSize: 10,
                            color: AppColors.bronzeLight,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Bottom copyright ───────────────────────────────────────
              Positioned(
                bottom: 48,
                left: 0,
                right: 0,
                child: FadeTransition(
                  opacity: _taglineFade,
                  child: Text(
                    '© 2026 Livora',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.textHint,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Grid Painter ──────────────────────────────────────────────────────────────
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = AppColors.surfaceBorder.withOpacity(0.28)
      ..strokeWidth = 0.5;
    const cell = 52.0;
    for (double x = 0; x < size.width; x += cell) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }
    for (double y = 0; y < size.height; y += cell) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }
    final dotPaint = Paint()
      ..color = AppColors.surfaceBorder.withOpacity(0.55)
      ..style = PaintingStyle.fill;
    for (double x = 0; x < size.width; x += cell) {
      for (double y = 0; y < size.height; y += cell) {
        canvas.drawCircle(Offset(x, y), 1.0, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}

// ── Arcs Painter ──────────────────────────────────────────────────────────────
class _ArcsPainter extends CustomPainter {
  final double sweep;
  final double rotate;

  const _ArcsPainter({required this.sweep, required this.rotate});

  @override
  void paint(Canvas canvas, Size size) {
    // Top-right arc cluster
    for (int i = 0; i < 5; i++) {
      final radius = 100.0 + i * 52.0;
      final opacity = (0.04 + i * 0.025) * sweep;
      canvas.save();
      canvas.translate(size.width, 0);
      canvas.rotate(rotate);
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: radius),
        math.pi / 2,
        (math.pi / 2) * sweep,
        false,
        Paint()
          ..color = AppColors.bronze.withOpacity(opacity)
          ..strokeWidth = i == 2 ? 1.5 : 0.8
          ..style = PaintingStyle.stroke,
      );
      canvas.restore();
    }

    // Bottom-left mirror arc cluster
    for (int i = 0; i < 3; i++) {
      final radius = 80.0 + i * 44.0;
      final opacity = (0.03 + i * 0.02) * sweep;
      canvas.save();
      canvas.translate(0, size.height);
      canvas.rotate(-rotate);
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: radius),
        -math.pi / 2,
        (math.pi / 2) * sweep,
        false,
        Paint()
          ..color = AppColors.cream.withOpacity(opacity)
          ..strokeWidth = 0.6
          ..style = PaintingStyle.stroke,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ArcsPainter old) =>
      old.sweep != sweep || old.rotate != rotate;
}

// ── Logo Mark Painter (animated path draw) ────────────────────────────────────
class _LogoMarkPainter extends CustomPainter {
  final double progress;
  const _LogoMarkPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;

    // All strokes share the same path-draw metric
    // Paths: backVertical, seat, frontLeg, bronzeCap, bronzeArmrest
    // We divide progress evenly across 5 strokes
    final strokeProgress = List.generate(
      5,
      (i) => ((progress - i * 0.18) / 0.28).clamp(0.0, 1.0),
    );

    final cream = Paint()
      ..color = AppColors.cream
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final bronze = Paint()
      ..color = AppColors.bronze
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // 0. Chair back — vertical
    _drawPartialLine(
      canvas,
      Offset(w * .26, h * .08),
      Offset(w * .26, h * .74),
      strokeProgress[0],
      cream,
    );

    // 1. Seat — horizontal
    _drawPartialLine(
      canvas,
      Offset(w * .26, h * .74),
      Offset(w * .84, h * .74),
      strokeProgress[1],
      cream,
    );

    // 2. Front leg
    _drawPartialLine(
      canvas,
      Offset(w * .72, h * .74),
      Offset(w * .72, h * .94),
      strokeProgress[2],
      cream,
    );

    // 3. Bronze cap (top of back)
    _drawPartialLine(
      canvas,
      Offset(w * .13, h * .08),
      Offset(w * .39, h * .08),
      strokeProgress[3],
      bronze,
    );

    // 4. Bronze armrest
    _drawPartialLine(
      canvas,
      Offset(w * .26, h * .55),
      Offset(w * .72, h * .55),
      strokeProgress[4],
      bronze
        ..color = AppColors.bronze.withOpacity(0.45)
        ..strokeWidth = 1.2,
    );
  }

  void _drawPartialLine(
    Canvas canvas,
    Offset start,
    Offset end,
    double t,
    Paint paint,
  ) {
    if (t <= 0) return;
    final actual = Offset.lerp(start, end, t.clamp(0.0, 1.0))!;
    canvas.drawLine(start, actual, paint);
  }

  @override
  bool shouldRepaint(covariant _LogoMarkPainter old) =>
      old.progress != progress;
}

// ── Wordmark with Shimmer ─────────────────────────────────────────────────────
class _WordmarkWithShimmer extends StatelessWidget {
  final double reveal;
  final double shimmerPos;

  const _WordmarkWithShimmer({
    required this.reveal,
    required this.shimmerPos,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Base wordmark — slides up from below
          Transform.translate(
            offset: Offset(0, (1.0 - reveal) * 28),
            child: Opacity(
              opacity: reveal,
              child: const Text(
                'LIVORA',
                style: TextStyle(
                  fontFamily: 'PlayfairDisplay',
                  fontSize: 46,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: 10.0,
                ),
              ),
            ),
          ),

          // Shimmer overlay — sweeps left to right
          if (reveal > 0.5)
            Positioned.fill(
              child: _ShimmerOverlay(position: shimmerPos),
            ),
        ],
      ),
    );
  }
}

class _ShimmerOverlay extends StatelessWidget {
  final double position;
  const _ShimmerOverlay({required this.position});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, constraints) {
        final width = constraints.maxWidth;
        return CustomPaint(
          painter: _ShimmerPainter(
            position: position,
            width: width,
          ),
        );
      },
    );
  }
}

class _ShimmerPainter extends CustomPainter {
  final double position;
  final double width;
  const _ShimmerPainter({required this.position, required this.width});

  @override
  void paint(Canvas canvas, Size size) {
    final x = position * width;
    final shineWidth = width * 0.35;

    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          AppColors.bronzeLight.withOpacity(0.25),
          AppColors.cream.withOpacity(0.55),
          AppColors.bronzeLight.withOpacity(0.25),
          Colors.transparent,
        ],
        stops: const [0.0, 0.3, 0.5, 0.7, 1.0],
      ).createShader(
        Rect.fromLTWH(x - shineWidth / 2, 0, shineWidth, size.height),
      )
      ..blendMode = BlendMode.srcATop;

    canvas.drawRect(
      Rect.fromLTWH(x - shineWidth / 2, 0, shineWidth, size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _ShimmerPainter old) =>
      old.position != position;
}
