import 'package:equatable/equatable.dart';
import '../../domain/entities/user.dart';

enum LoginStatus { initial, loading, success, failure }
enum ForgotPasswordStatus { idle, loading, sent, failure }

class LoginState extends Equatable {
  final LoginStatus status;
  final String email;
  final String password;
  final bool isPasswordVisible;

  // ── Touched flags — errors only show after blur or submit ─────────────────
  final bool emailTouched;
  final bool passwordTouched;

  final String? emailError;
  final String? passwordError;
  final String? errorMessage;
  final User? user;

  // ── Forgot password ───────────────────────────────────────────────────────
  final ForgotPasswordStatus forgotPasswordStatus;
  final String? forgotPasswordError;

  const LoginState({
    this.status = LoginStatus.initial,
    this.email = '',
    this.password = '',
    this.isPasswordVisible = false,
    this.emailTouched = false,
    this.passwordTouched = false,
    this.emailError,
    this.passwordError,
    this.errorMessage,
    this.user,
    this.forgotPasswordStatus = ForgotPasswordStatus.idle,
    this.forgotPasswordError,
  });

  bool get isLoading => status == LoginStatus.loading;
  bool get isForgotLoading => forgotPasswordStatus == ForgotPasswordStatus.loading;

  // Show error only when field has been touched (blurred or submitted)
  String? get visibleEmailError => emailTouched ? emailError : null;
  String? get visiblePasswordError => passwordTouched ? passwordError : null;

  bool get isFormValid =>
      emailError == null &&
      passwordError == null &&
      email.isNotEmpty &&
      password.isNotEmpty;

  LoginState copyWith({
    LoginStatus? status,
    String? email,
    String? password,
    bool? isPasswordVisible,
    bool? emailTouched,
    bool? passwordTouched,
    String? emailError,
    String? passwordError,
    String? errorMessage,
    User? user,
    ForgotPasswordStatus? forgotPasswordStatus,
    String? forgotPasswordError,
    bool clearErrors = false,
    bool clearForgot = false,
  }) {
    return LoginState(
      status: status ?? this.status,
      email: email ?? this.email,
      password: password ?? this.password,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
      emailTouched: emailTouched ?? this.emailTouched,
      passwordTouched: passwordTouched ?? this.passwordTouched,
      emailError: clearErrors ? null : (emailError ?? this.emailError),
      passwordError: clearErrors ? null : (passwordError ?? this.passwordError),
      errorMessage: clearErrors ? null : (errorMessage ?? this.errorMessage),
      user: user ?? this.user,
      forgotPasswordStatus: clearForgot
          ? ForgotPasswordStatus.idle
          : (forgotPasswordStatus ?? this.forgotPasswordStatus),
      forgotPasswordError: clearForgot
          ? null
          : (forgotPasswordError ?? this.forgotPasswordError),
    );
  }

  @override
  List<Object?> get props => [
        status, email, password, isPasswordVisible,
        emailTouched, passwordTouched,
        emailError, passwordError, errorMessage, user,
        forgotPasswordStatus, forgotPasswordError,
      ];
}
