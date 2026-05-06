import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/services/first_launch_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../widgets/onboarding_illustration.dart';
import '../widgets/page_indicator_dots.dart';
import 'onboarding_data.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final _pageCtrl = PageController();
  int _current = 0;

  late final AnimationController _illCtrl;
  late final AnimationController _contentCtrl;
  late final Animation<double> _contentFade;
  late final Animation<Offset> _contentSlide;

  @override
  void initState() {
    super.initState();

    _illCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _contentCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _contentFade = CurvedAnimation(
      parent: _contentCtrl,
      curve: Curves.easeOut,
    );
    _contentSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _contentCtrl,
      curve: Curves.easeOutCubic,
    ));
    _contentCtrl.forward();
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _illCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _onNext() async {
    if (_current < kOnboardingPages.length - 1) {
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 480),
        curve: Curves.easeInOutCubic,
      );
    } else {
      await FirstLaunchService.markOnboardingComplete();
      if (mounted) context.goNamed(AppRoutes.login);
    }
  }

  Future<void> _onSkip() async {
    await FirstLaunchService.markOnboardingComplete();
    if (mounted) context.goNamed(AppRoutes.login);
  }

  void _onPageChanged(int index) {
    setState(() => _current = index);
    _contentCtrl.forward(from: 0);
    _illCtrl.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final page = kOnboardingPages[_current];
    final isLast = _current == kOnboardingPages.length - 1;

    return Scaffold(
      backgroundColor: AppColors.ink,
      body: Stack(
        children: [
          // ── Background grid ──────────────────────────────────────────
          Positioned.fill(
            child: CustomPaint(painter: _OnboardingGridPainter()),
          ),

          // ── PageView for swipe ───────────────────────────────────────
          PageView.builder(
            controller: _pageCtrl,
            onPageChanged: _onPageChanged,
            itemCount: kOnboardingPages.length,
            itemBuilder: (_, i) => const SizedBox.expand(),
          ),

          // ── Illustration (top half) ──────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: mq.size.height * 0.52,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: child,
              ),
              child: OnboardingIllustration(
                key: ValueKey(_current),
                pageIndex: _current,
                animation: _illCtrl,
              ),
            ),
          ),

          // ── Content card (bottom) ────────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.ink,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 32,
                    offset: const Offset(0, -8),
                  ),
                ],
              ),
              padding: EdgeInsets.fromLTRB(
                  32, 32, 32, 32 + mq.padding.bottom),
              child: FadeTransition(
                opacity: _contentFade,
                child: SlideTransition(
                  position: _contentSlide,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Label chip
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: AppColors.surfaceBorder, width: 1),
                        ),
                        child: Text(
                          page.label,
                          style: AppTextStyles.labelSm.copyWith(
                            color: page.accentColor,
                            letterSpacing: 2.0,
                            fontSize: 10,
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Title
                      Text(page.title, style: AppTextStyles.displayMd),

                      const SizedBox(height: 14),

                      // Subtitle
                      Text(
                        page.subtitle,
                        style: AppTextStyles.bodyMd.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.65,
                        ),
                      ),

                      const SizedBox(height: 36),

                      // Bottom row: dots + CTA
                      Row(
                        children: [
                          PageIndicatorDots(
                            count: kOnboardingPages.length,
                            current: _current,
                          ),
                          const Spacer(),
                          // Skip (only on non-last pages)
                          if (!isLast)
                            GestureDetector(
                              onTap: _onSkip,
                              child: Text(
                                'Skip',
                                style: AppTextStyles.bodyMd.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          if (!isLast) const SizedBox(width: 20),
                          // Next / Get Started button
                          _NextButton(
                            label:
                                isLast ? 'Get Started' : 'Next',
                            accentColor: page.accentColor,
                            onTap: _onNext,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ── Logo mark (top-left) ─────────────────────────────────────
          Positioned(
            top: mq.padding.top + 16,
            left: 24,
            child: _MiniLogo(),
          ),
        ],
      ),
    );
  }
}

// ── Next / Get Started button ─────────────────────────────────────────────────
class _NextButton extends StatelessWidget {
  final String label;
  final Color accentColor;
  final VoidCallback onTap;

  const _NextButton({
    required this.label,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: accentColor,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Center(
          child: Text(
            label,
            style: AppTextStyles.button.copyWith(
              color: AppColors.ink,
              letterSpacing: 0.8,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Mini logo mark for top-left ───────────────────────────────────────────────
class _MiniLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: const Size(22, 22),
          painter: _MiniLogoPainter(),
        ),
        const SizedBox(width: 8),
        const Text(
          'LIVORA',
          style: TextStyle(
            fontFamily: 'PlayfairDisplay',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: 3.5,
          ),
        ),
      ],
    );
  }
}

class _MiniLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final cream = Paint()
      ..color = AppColors.cream
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final bronze = Paint()
      ..color = AppColors.bronze
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(Offset(w * .26, h * .08), Offset(w * .26, h * .74), cream);
    canvas.drawLine(Offset(w * .26, h * .74), Offset(w * .84, h * .74), cream);
    canvas.drawLine(Offset(w * .72, h * .74), Offset(w * .72, h * .94), cream);
    canvas.drawLine(Offset(w * .13, h * .08), Offset(w * .39, h * .08), bronze);
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}

// ── Background grid ───────────────────────────────────────────────────────────
class _OnboardingGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.surfaceBorder.withOpacity(0.22)
      ..strokeWidth = 0.5;
    const cell = 52.0;
    for (double x = 0; x < size.width; x += cell) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (double y = 0; y < size.height; y += cell) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}
