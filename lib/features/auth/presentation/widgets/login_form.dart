import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../bloc/login_bloc.dart';
import '../bloc/login_event.dart';
import '../bloc/login_state.dart';
import 'livora_text_field.dart';
import 'primary_button.dart';
import 'social_login_button.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _emailController    = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocus         = FocusNode();
  final _passwordFocus      = FocusNode();

  @override
  void initState() {
    super.initState();

    // Fire blur events when focus leaves each field — this triggers validation display
    _emailFocus.addListener(() {
      if (!_emailFocus.hasFocus && mounted) {
        context.read<LoginBloc>().add(const LoginEmailUnfocused());
      }
    });
    _passwordFocus.addListener(() {
      if (!_passwordFocus.hasFocus && mounted) {
        context.read<LoginBloc>().add(const LoginPasswordUnfocused());
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _onSubmit(BuildContext context) {
    _emailFocus.unfocus();
    _passwordFocus.unfocus();
    final state = context.read<LoginBloc>().state;
    context.read<LoginBloc>().add(
          LoginSubmitted(email: state.email, password: state.password),
        );
  }

  void _showForgotPasswordDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<LoginBloc>(),
        child: const _ForgotPasswordSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoginBloc, LoginState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == LoginStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle_outline,
                      color: AppColors.success, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Welcome back, ${state.user?.name ?? state.user?.email ?? ''}!',
                      style: AppTextStyles.bodyMd
                          .copyWith(color: AppColors.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
          );
          context.goNamed(AppRoutes.home);
        }
        if (state.status == LoginStatus.failure &&
            state.errorMessage != null) {
          _showErrorSnackBar(context, state.errorMessage!);
        }
      },
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Email ──────────────────────────────────────────────────────
            LivoraTextField(
              label: 'Email',
              hint: 'your@email.com',
              controller: _emailController,
              focusNode: _emailFocus,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              // Only show error after blur or submit attempt
              errorText: state.visibleEmailError,
              onChanged: (v) =>
                  context.read<LoginBloc>().add(LoginEmailChanged(v)),
              onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
            ),

            const SizedBox(height: 20),

            // ── Password ───────────────────────────────────────────────────
            LivoraTextField(
              label: 'Password',
              hint: '••••••••',
              controller: _passwordController,
              focusNode: _passwordFocus,
              obscureText: !state.isPasswordVisible,
              textInputAction: TextInputAction.done,
              // Only show error after blur or submit attempt
              errorText: state.visiblePasswordError,
              onChanged: (v) =>
                  context.read<LoginBloc>().add(LoginPasswordChanged(v)),
              onFieldSubmitted: (_) => _onSubmit(context),
              suffixIcon: IconButton(
                onPressed: () => context
                    .read<LoginBloc>()
                    .add(const LoginPasswordVisibilityToggled()),
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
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

            const SizedBox(height: 12),

            // ── Forgot Password ────────────────────────────────────────────
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () => _showForgotPasswordDialog(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    'Forgot password?',
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.bronzeLight,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.bronzeLight.withOpacity(0.4),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 28),

            // ── Primary CTA ────────────────────────────────────────────────
            PrimaryButton(
              label: 'Sign In',
              isLoading: state.isLoading,
              isEnabled: state.email.isNotEmpty && state.password.isNotEmpty,
              onPressed: () => _onSubmit(context),
            ),

            const SizedBox(height: 28),

            // ── Divider ────────────────────────────────────────────────────
            const Row(
              children: [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text('or continue with',
                      style: AppTextStyles.bodySm),
                ),
                Expanded(child: Divider()),
              ],
            ),

            const SizedBox(height: 24),

            // ── Social Buttons ─────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: SocialLoginButton(
                    label: 'Google',
                    icon: CustomPaint(
                      painter: _GoogleIconPainter(),
                    ),
                    onPressed: () => context
                        .read<LoginBloc>()
                        .add(const LoginWithGoogleSubmitted()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SocialLoginButton(
                    label: 'Apple',
                    icon: const Icon(
                      Icons.apple,
                      color: AppColors.textPrimary,
                      size: 20,
                    ),
                    onPressed: () {
                      // TODO: Apple sign-in (Phase +)
                    },
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _showErrorSnackBar(BuildContext context, String message) {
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
                  message,
                  style: AppTextStyles.bodyMd
                      .copyWith(color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
        ),
      );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Forgot Password Bottom Sheet
// ─────────────────────────────────────────────────────────────────────────────
class _ForgotPasswordSheet extends StatefulWidget {
  const _ForgotPasswordSheet();

  @override
  State<_ForgotPasswordSheet> createState() => _ForgotPasswordSheetState();
}

class _ForgotPasswordSheetState extends State<_ForgotPasswordSheet> {
  final _ctrl  = TextEditingController();
  String? _localError;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _send(BuildContext context) {
    final error = Validators.email(_ctrl.text);
    if (error != null) {
      setState(() => _localError = error);
      return;
    }
    setState(() => _localError = null);
    context.read<LoginBloc>().add(ForgotPasswordRequested(_ctrl.text));
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);

    return BlocConsumer<LoginBloc, LoginState>(
      listenWhen: (prev, curr) =>
          prev.forgotPasswordStatus != curr.forgotPasswordStatus,
      listener: (context, state) {
        if (state.forgotPasswordStatus == ForgotPasswordStatus.sent) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.mark_email_read_outlined,
                      color: AppColors.success, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Password reset email sent. Check your inbox.',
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
      builder: (context, state) {
        final isLoading = state.isForgotLoading;
        final serverError = state.forgotPasswordStatus ==
                ForgotPasswordStatus.failure
            ? state.forgotPasswordError
            : null;

        return Container(
          padding: EdgeInsets.fromLTRB(
              28, 28, 28, 28 + mq.viewInsets.bottom),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.bronze.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.lock_reset_rounded,
                    color: AppColors.bronze, size: 24),
              ),
              const SizedBox(height: 16),

              Text('Reset your password',
                  style: AppTextStyles.displayMd.copyWith(fontSize: 22)),
              const SizedBox(height: 6),
              const Text(
                'Enter your email and we\'ll send you a link to reset your password.',
                style: AppTextStyles.bodyMd,
              ),
              const SizedBox(height: 24),

              // Email field
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('EMAIL', style: AppTextStyles.labelSm),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _ctrl,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    style: AppTextStyles.bodyLg
                        .copyWith(color: AppColors.textPrimary),
                    cursorColor: AppColors.bronze,
                    onChanged: (_) {
                      if (_localError != null) {
                        setState(() => _localError = null);
                      }
                    },
                    onFieldSubmitted: (_) => _send(context),
                    decoration: InputDecoration(
                      hintText: 'your@email.com',
                      errorText: _localError ?? serverError,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Send button
              PrimaryButton(
                label: isLoading ? '' : 'Send Reset Link',
                isLoading: isLoading,
                isEnabled: true,
                onPressed: () => _send(context),
              ),

              const SizedBox(height: 12),

              // Cancel
              Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Cancel',
                    style: AppTextStyles.bodyMd
                        .copyWith(color: AppColors.textSecondary),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Google Icon Painter ───────────────────────────────────────────────────────
class _GoogleIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFF4285F4));
    final white = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
        Rect.fromCircle(center: c, radius: r * 0.56), -0.55, 4.8, false, white);
    canvas.drawLine(c, Offset(c.dx + r * 0.52, c.dy), white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}
