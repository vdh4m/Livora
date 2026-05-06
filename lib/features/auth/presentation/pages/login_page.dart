import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../injection/injection_container.dart';
import '../bloc/login_bloc.dart';
import '../widgets/background_painters.dart';
import '../widgets/livora_logo.dart';
import '../widgets/login_form.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  static Route<void> route() =>
      MaterialPageRoute<void>(builder: (_) => const LoginPage());

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LoginBloc>(),
      child: const _LoginView(),
    );
  }
}

// ── View ─────────────────────────────────────────────────────────────────────
class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double>  _fade;
  late final Animation<Offset>  _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fade = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.1, 1.0, curve: Curves.easeOutCubic),
    ));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mq             = MediaQuery.of(context);
    final screenH        = mq.size.height;
    final bottomPad      = mq.padding.bottom;
    final topPad         = mq.padding.top;
    const heroFraction   = 0.38;

    return Scaffold(
      backgroundColor: AppColors.ink,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // ── Background grid ─────────────────────────────────────────────
          const Positioned.fill(
            child: CustomPaint(painter: BackgroundPatternPainter()),
          ),

          // ── Decorative arcs (top-right) ──────────────────────────────────
          const Positioned(
            top: 0, right: 0,
            child: SizedBox(
              width: 240, height: 240,
              child: CustomPaint(painter: DecorativeArcPainter()),
            ),
          ),

          // ── Hero furniture mosaic ────────────────────────────────────────
          Positioned(
            top: 0, left: 0, right: 0,
            height: screenH * heroFraction,
            child: const _HeroMosaic(),
          ),

          // ── Scrollable content ───────────────────────────────────────────
          Positioned.fill(
            child: SafeArea(
              bottom: false,
              child: FadeTransition(
                opacity: _fade,
                child: SlideTransition(
                  position: _slide,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Spacer so card sits below hero
                        SizedBox(height: screenH * heroFraction - 60),

                        // ── Content card ─────────────────────────────────
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.ink,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(28),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.45),
                                blurRadius: 32,
                                offset: const Offset(0, -8),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding:
                                const EdgeInsets.fromLTRB(28, 20, 28, 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // drag handle
                                Center(
                                  child: Container(
                                    width: 36, height: 4,
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceBorder,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 32),

                                // headline
                                const Text(
                                  'Welcome\nback.',
                                  style: AppTextStyles.displayLg,
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Sign in to continue designing your space.',
                                  style: AppTextStyles.bodyMd,
                                ),
                                const SizedBox(height: 36),

                                // form
                                const LoginForm(),

                                const SizedBox(height: 32),

                                // register link
                                const _RegisterPrompt(),

                                SizedBox(height: 24 + bottomPad),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Logo — floats over hero ──────────────────────────────────────
          Positioned(
            top: topPad + 20,
            left: 28,
            child: FadeTransition(
              opacity: _fade,
              child: const LivoraLogo(size: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Hero Mosaic ───────────────────────────────────────────────────────────────
class _HeroMosaic extends StatelessWidget {
  const _HeroMosaic();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Row(
          children: [
            Expanded(
              flex: 5,
              child: _FurniturePanel(
                bgColor: const Color(0xFF1A1410),
                painter: _SofaPainter(),
              ),
            ),
            const SizedBox(width: 2),
            Expanded(
              flex: 3,
              child: Column(
                children: [
                  Expanded(
                    child: _FurniturePanel(
                      bgColor: const Color(0xFF130E0C),
                      painter: _LampPainter(),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Expanded(
                    child: _FurniturePanel(
                      bgColor: const Color(0xFF1C1510),
                      painter: _ChairPainter(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        // bottom gradient
        Positioned(
          bottom: 0, left: 0, right: 0, height: 140,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  AppColors.ink.withOpacity(0.55),
                  AppColors.ink,
                ],
              ),
            ),
          ),
        ),

        // top gradient
        Positioned(
          top: 0, left: 0, right: 0, height: 80,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.ink.withOpacity(0.5),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FurniturePanel extends StatelessWidget {
  final Color bgColor;
  final CustomPainter painter;

  const _FurniturePanel({required this.bgColor, required this.painter});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: bgColor,
      child: CustomPaint(painter: painter, child: const SizedBox.expand()),
    );
  }
}

// ── Furniture Painters ────────────────────────────────────────────────────────
class _SofaPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;

    // Ambient glow
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, 0.3),
          radius: 0.7,
          colors: [
            AppColors.bronze.withOpacity(0.08),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    final fill   = Paint()..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color     = AppColors.bronze.withOpacity(0.2)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    // Base
    fill.color = const Color(0xFF3D2E1E);
    final base = Path()
      ..moveTo(w * .08, h * .72)
      ..lineTo(w * .08, h * .58)
      ..quadraticBezierTo(w * .08, h * .50, w * .14, h * .50)
      ..lineTo(w * .86, h * .50)
      ..quadraticBezierTo(w * .92, h * .50, w * .92, h * .58)
      ..lineTo(w * .92, h * .72)
      ..close();
    canvas.drawPath(base, fill);
    canvas.drawPath(base, stroke);

    // Back
    fill.color = const Color(0xFF332416);
    final back = Path()
      ..moveTo(w * .08, h * .50)
      ..lineTo(w * .08, h * .30)
      ..quadraticBezierTo(w * .08, h * .24, w * .14, h * .24)
      ..lineTo(w * .86, h * .24)
      ..quadraticBezierTo(w * .92, h * .24, w * .92, h * .30)
      ..lineTo(w * .92, h * .50);
    canvas.drawPath(back, fill);
    canvas.drawPath(back, stroke);

    // Cushions
    for (int i = 0; i < 3; i++) {
      final cx = w * (0.18 + i * 0.25);
      fill.color = const Color(0xFF4A3828);
      final cushion = Path()
        ..moveTo(cx, h * .50)
        ..quadraticBezierTo(cx + w * .04, h * .38, cx + w * .10, h * .39)
        ..quadraticBezierTo(cx + w * .18, h * .38, cx + w * .20, h * .50)
        ..close();
      canvas.drawPath(cushion, fill);
      canvas.drawPath(cushion, stroke);
    }

    // Legs
    final leg = Paint()
      ..color     = const Color(0xFF8B6340)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(w * .15, h * .72), Offset(w * .15, h * .82), leg);
    canvas.drawLine(Offset(w * .85, h * .72), Offset(w * .85, h * .82), leg);

    // Floor shadow
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(w * .50, h * .87), width: w * .70, height: h * .04),
      Paint()..color = Colors.black.withOpacity(0.3),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}

class _LampPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;

    // Warm glow
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.3),
          radius: 0.8,
          colors: [
            const Color(0xFFD4860A).withOpacity(0.15),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    final shade = Paint()..color = const Color(0xFF5C3D1E);
    final shadePath = Path()
      ..moveTo(w * .28, h * .38)
      ..lineTo(w * .16, h * .62)
      ..lineTo(w * .84, h * .62)
      ..lineTo(w * .72, h * .38)
      ..close();
    canvas.drawPath(shadePath, shade);
    canvas.drawPath(
      shadePath,
      Paint()
        ..color = AppColors.bronze.withOpacity(0.3)
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke,
    );

    // Stem
    canvas.drawLine(
      Offset(w * .5, h * .62),
      Offset(w * .5, h * .86),
      Paint()
        ..color = const Color(0xFF8B6340)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );

    // Base
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(w * .5, h * .88), width: w * .44, height: h * .04),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF8B6340),
    );

    // Bulb glow
    canvas.drawCircle(
      Offset(w * .5, h * .40),
      w * .07,
      Paint()..color = const Color(0xFFFFCC66).withOpacity(0.6),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}

class _ChairPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final fill = Paint()..style = PaintingStyle.fill;

    // Seat
    fill.color = const Color(0xFF3D2E1E);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .12, h * .44, w * .76, h * .18),
        const Radius.circular(4),
      ),
      fill,
    );

    // Back panels
    fill.color = const Color(0xFF2A1E12);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .12, h * .18, w * .18, h * .28),
        const Radius.circular(4),
      ),
      fill,
    );
    fill.color = const Color(0xFF3D2E1E);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .70, h * .18, w * .18, h * .28),
        const Radius.circular(4),
      ),
      fill,
    );

    // Legs
    final leg = Paint()
      ..color = const Color(0xFF8B6340)
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final pts in [
      [.20, .62, .15, .82],
      [.80, .62, .85, .82],
      [.25, .62, .22, .82],
      [.75, .62, .78, .82],
    ]) {
      canvas.drawLine(
        Offset(w * pts[0], h * pts[1]),
        Offset(w * pts[2], h * pts[3]),
        leg,
      );
    }

    // Floor shadow
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(w * .50, h * .87), width: w * .60, height: h * .025),
      Paint()..color = Colors.black.withOpacity(0.25),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}

// ── Register Prompt ───────────────────────────────────────────────────────────
class _RegisterPrompt extends StatelessWidget {
  const _RegisterPrompt();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("Don't have an account? ", style: AppTextStyles.bodyMd),
          GestureDetector(
            onTap: () => context.goNamed(AppRoutes.register),
            child: Text(
              'Create one',
              style: AppTextStyles.bodyMd.copyWith(
                color: AppColors.bronzeLight,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.bronzeLight.withOpacity(0.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
