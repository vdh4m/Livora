import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:math' as math;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../bloc/design_generator_bloc.dart';
import '../bloc/design_generator_state.dart';
import 'design_results_page.dart';

class DesignLoadingPage extends StatefulWidget {
  const DesignLoadingPage({super.key});

  @override
  State<DesignLoadingPage> createState() => _DesignLoadingPageState();
}

class _DesignLoadingPageState extends State<DesignLoadingPage>
    with TickerProviderStateMixin {
  late final AnimationController _rotateCtrl;
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _rotateCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _rotateCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DesignGeneratorBloc, DesignGeneratorState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == DesignGeneratorStatus.success) {
          // ✅ FIX: read bloc BEFORE any async gap or navigation call
          // so it's captured while context is still active.
          final bloc = context.read<DesignGeneratorBloc>();

          if (!mounted) return;

          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: bloc,   // ← use captured reference, not context.read inside builder
                child: const DesignResultsPage(),
              ),
            ),
          );
        }

        if (state.status == DesignGeneratorStatus.failure) {
          if (!mounted) return;
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.errorMessage ?? 'Generation failed. Please try again.',
                style: AppTextStyles.bodyMd
                    .copyWith(color: AppColors.textPrimary),
              ),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.ink,
        body: SafeArea(
          child: BlocBuilder<DesignGeneratorBloc, DesignGeneratorState>(
            builder: (context, state) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Animated spinner
                      AnimatedBuilder(
                        animation: Listenable.merge([_rotateCtrl, _pulseCtrl]),
                        builder: (_, __) => CustomPaint(
                          size: const Size(120, 120),
                          painter: _SpinnerPainter(
                            rotation: _rotateCtrl.value,
                            pulse: _pulseCtrl.value,
                          ),
                        ),
                      ),

                      const SizedBox(height: 40),

                      // Animated step message
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 500),
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.3),
                              end: Offset.zero,
                            ).animate(anim),
                            child: child,
                          ),
                        ),
                        child: Text(
                          state.loadingMessage,
                          key: ValueKey(state.loadingMessage),
                          style: AppTextStyles.displayMd
                              .copyWith(fontSize: 20),
                          textAlign: TextAlign.center,
                        ),
                      ),

                      const SizedBox(height: 14),

                      Text(
                        'Your AI designer is at work.\nThis takes about 20–30 seconds.',
                        style: AppTextStyles.bodyMd,
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 40),

                      // Bouncing dots
                      AnimatedBuilder(
                        animation: _pulseCtrl,
                        builder: (_, __) => Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(3, (i) {
                            final delay = i * 0.33;
                            final p = ((_pulseCtrl.value + delay) % 1.0);
                            return Container(
                              margin: const EdgeInsets.symmetric(horizontal: 5),
                              width: 8 + p * 4,
                              height: 8 + p * 4,
                              decoration: BoxDecoration(
                                color: AppColors.bronze
                                    .withOpacity(0.3 + p * 0.7),
                                shape: BoxShape.circle,
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  final double rotation;
  final double pulse;
  const _SpinnerPainter({required this.rotation, required this.pulse});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2, cy = size.height / 2, r = size.width / 2;
    canvas.translate(cx, cy);
    canvas.rotate(rotation * 2 * math.pi);

    for (int i = 0; i < 4; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: r - 4),
        i * math.pi / 2,
        math.pi / 3,
        false,
        Paint()
          ..color = AppColors.bronze.withOpacity(0.5 + i * 0.1)
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
    }

    canvas.drawCircle(Offset.zero, r * 0.55,
        Paint()..color = AppColors.surfaceElevated);
    canvas.drawCircle(Offset.zero, (r * 0.25) + pulse * 6,
        Paint()..color = AppColors.bronze.withOpacity(0.8 - pulse * 0.3));

    final cream = Paint()
      ..color = AppColors.cream.withOpacity(0.9)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final s = r * 0.28;
    canvas.drawLine(Offset(-s * .5, -s), Offset(-s * .5, s * .6), cream);
    canvas.drawLine(Offset(-s * .5, s * .6), Offset(s * .6, s * .6), cream);
    canvas.drawLine(Offset(s * .3, s * .6), Offset(s * .3, s), cream);
    canvas.drawLine(
      Offset(-s * .8, -s), Offset(-s * .2, -s),
      Paint()
        ..color = AppColors.bronze
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _SpinnerPainter old) =>
      old.rotation != rotation || old.pulse != pulse;
}