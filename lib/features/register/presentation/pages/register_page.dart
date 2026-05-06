import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../injection/injection_container.dart';
import '../../../auth/presentation/widgets/background_painters.dart';
import '../../../auth/presentation/widgets/livora_logo.dart';
import '../../../auth/presentation/widgets/livora_text_field.dart';
import '../../../auth/presentation/widgets/primary_button.dart';
import '../bloc/register_bloc.dart';
import '../widgets/role_selector.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  static Route<void> route() =>
      MaterialPageRoute<void>(builder: (_) => const RegisterPage());

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<RegisterBloc>(),
      child: const _RegisterView(),
    );
  }
}

class _RegisterView extends StatefulWidget {
  const _RegisterView();
  @override
  State<_RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<_RegisterView>
    with SingleTickerProviderStateMixin {
  final _nameCtrl     = TextEditingController();
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _nameFocus    = FocusNode();
  final _emailFocus   = FocusNode();
  final _passwordFocus = FocusNode();

  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    // Blur listeners — trigger validation display when field loses focus
    _nameFocus.addListener(() {
      if (!_nameFocus.hasFocus && mounted) {
        context.read<RegisterBloc>().add(const RegisterNameUnfocused());
      }
    });
    _emailFocus.addListener(() {
      if (!_emailFocus.hasFocus && mounted) {
        context.read<RegisterBloc>().add(const RegisterEmailUnfocused());
      }
    });
    _passwordFocus.addListener(() {
      if (!_passwordFocus.hasFocus && mounted) {
        context.read<RegisterBloc>().add(const RegisterPasswordUnfocused());
      }
    });
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  void _onSubmit(BuildContext context) {
    _nameFocus.unfocus();
    _emailFocus.unfocus();
    _passwordFocus.unfocus();
    context.read<RegisterBloc>().add(const RegisterSubmitted());
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);

    return BlocListener<RegisterBloc, RegisterState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == RegisterStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle_outline,
                      color: AppColors.success, size: 18),
                  const SizedBox(width: 10),
                  Text(
                    'Welcome to Livora, ${state.user?.name ?? ''}!',
                    style: AppTextStyles.bodyMd
                        .copyWith(color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
          );
          context.goNamed(AppRoutes.home);
        }
        if (state.status == RegisterStatus.failure &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(Icons.error_outline,
                        color: AppColors.error, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        state.errorMessage!,
                        style: AppTextStyles.bodyMd
                            .copyWith(color: AppColors.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
            );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.ink,
        resizeToAvoidBottomInset: true,
        body: Stack(
          children: [
            // Background grid
            const Positioned.fill(
              child: CustomPaint(painter: BackgroundPatternPainter()),
            ),
            // Bronze arcs
            const Positioned(
              top: 0, right: 0,
              child: SizedBox(
                width: 200, height: 200,
                child: CustomPaint(painter: DecorativeArcPainter()),
              ),
            ),
            // Scrollable content
            Positioned.fill(
              child: SafeArea(
                bottom: false,
                child: FadeTransition(
                  opacity: _fade,
                  child: SlideTransition(
                    position: _slide,
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                          28, 24, 28, 24 + mq.padding.bottom),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Header row ──────────────────────────────
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () => context.goNamed(AppRoutes.login),
                                child: Container(
                                  width: 40, height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceElevated,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color: AppColors.surfaceBorder,
                                        width: 1),
                                  ),
                                  child: const Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    size: 16,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              const LivoraLogo(size: 0.6),
                            ],
                          ),

                          const SizedBox(height: 36),

                          // ── Headline ─────────────────────────────────
                          const Text(
                            'Create your\naccount.',
                            style: AppTextStyles.displayLg,
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Join thousands designing their perfect space.',
                            style: AppTextStyles.bodyMd,
                          ),

                          const SizedBox(height: 36),

                          // ── Role selector ─────────────────────────────
                          BlocBuilder<RegisterBloc, RegisterState>(
                            buildWhen: (prev, curr) =>
                                prev.role != curr.role,
                            builder: (context, state) => RoleSelector(
                              selected: state.role,
                              onChanged: (role) => context
                                  .read<RegisterBloc>()
                                  .add(RegisterRoleChanged(role)),
                            ),
                          ),

                          const SizedBox(height: 28),

                          // ── Name ──────────────────────────────────────
                          BlocBuilder<RegisterBloc, RegisterState>(
                            buildWhen: (prev, curr) =>
                                prev.nameError != curr.nameError ||
                                prev.status != curr.status,
                            builder: (context, state) => LivoraTextField(
                              label: 'Full Name',
                              hint: 'Ahmed Mohamed',
                              controller: _nameCtrl,
                              focusNode: _nameFocus,
                              keyboardType: TextInputType.name,
                              textInputAction: TextInputAction.next,
                              errorText: state.visibleNameError,
                              onChanged: (v) => context
                                  .read<RegisterBloc>()
                                  .add(RegisterNameChanged(v)),
                              onFieldSubmitted: (_) =>
                                  _emailFocus.requestFocus(),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // ── Email ─────────────────────────────────────
                          BlocBuilder<RegisterBloc, RegisterState>(
                            buildWhen: (prev, curr) =>
                                prev.emailError != curr.emailError,
                            builder: (context, state) => LivoraTextField(
                              label: 'Email',
                              hint: 'your@email.com',
                              controller: _emailCtrl,
                              focusNode: _emailFocus,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              errorText: state.visibleEmailError,
                              onChanged: (v) => context
                                  .read<RegisterBloc>()
                                  .add(RegisterEmailChanged(v)),
                              onFieldSubmitted: (_) =>
                                  _passwordFocus.requestFocus(),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // ── Password ──────────────────────────────────
                          BlocBuilder<RegisterBloc, RegisterState>(
                            buildWhen: (prev, curr) =>
                                prev.passwordError != curr.passwordError ||
                                prev.isPasswordVisible !=
                                    curr.isPasswordVisible,
                            builder: (context, state) => LivoraTextField(
                              label: 'Password',
                              hint: '••••••••',
                              controller: _passwordCtrl,
                              focusNode: _passwordFocus,
                              obscureText: !state.isPasswordVisible,
                              textInputAction: TextInputAction.done,
                              errorText: state.visiblePasswordError,
                              onChanged: (v) => context
                                  .read<RegisterBloc>()
                                  .add(RegisterPasswordChanged(v)),
                              onFieldSubmitted: (_) => _onSubmit(context),
                              suffixIcon: IconButton(
                                onPressed: () => context
                                    .read<RegisterBloc>()
                                    .add(
                                        const RegisterPasswordVisibilityToggled()),
                                icon: AnimatedSwitcher(
                                  duration:
                                      const Duration(milliseconds: 200),
                                  child: Icon(
                                    state.isPasswordVisible
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    key: ValueKey(state.isPasswordVisible),
                                    color: AppColors.textSecondary,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 8),

                          // Password hint
                          Text(
                            'Min. 8 characters, one uppercase, one number.',
                            style: AppTextStyles.bodySm.copyWith(
                              color: AppColors.textHint,
                              fontSize: 11,
                            ),
                          ),

                          const SizedBox(height: 32),

                          // ── Submit button ─────────────────────────────
                          BlocBuilder<RegisterBloc, RegisterState>(
                            buildWhen: (prev, curr) =>
                                prev.status != curr.status ||
                                prev.isFormValid != curr.isFormValid,
                            builder: (context, state) => PrimaryButton(
                              label: 'Create Account',
                              isLoading: state.isLoading,
                              isEnabled: state.isFormValid,
                              onPressed: () => _onSubmit(context),
                            ),
                          ),

                          const SizedBox(height: 28),

                          // ── Login link ────────────────────────────────
                          Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'Already have an account? ',
                                  style: AppTextStyles.bodyMd,
                                ),
                                GestureDetector(
                                  onTap: () =>
                                      context.goNamed(AppRoutes.login),
                                  child: Text(
                                    'Sign in',
                                    style: AppTextStyles.bodyMd.copyWith(
                                      color: AppColors.bronzeLight,
                                      fontWeight: FontWeight.w600,
                                      decoration: TextDecoration.underline,
                                      decorationColor:
                                          AppColors.bronzeLight
                                              .withOpacity(0.4),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          // ── Terms note ────────────────────────────────
                          Text(
                            'By creating an account you agree to our Terms of Service and Privacy Policy.',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodySm.copyWith(
                              color: AppColors.textHint,
                              fontSize: 11,
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
