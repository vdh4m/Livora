import 'package:flutter_bloc/flutter_bloc.dart';
// ignore: unused_import
import '../../../../core/errors/firebase_auth_exceptions.dart';
import '../../../../core/utils/validators.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/sign_in_with_google_usecase.dart';
import 'login_event.dart';
import 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final LoginUseCase _loginUseCase;
  final SignInWithGoogleUseCase _googleUseCase;
  final AuthRemoteDataSource _authDataSource;

  LoginBloc({
    required LoginUseCase loginUseCase,
    required SignInWithGoogleUseCase signInWithGoogleUseCase,
    required AuthRemoteDataSource authDataSource,
  })  : _loginUseCase = loginUseCase,
        _googleUseCase = signInWithGoogleUseCase,
        _authDataSource = authDataSource,
        super(const LoginState()) {
    on<LoginEmailChanged>(_onEmailChanged);
    on<LoginPasswordChanged>(_onPasswordChanged);
    on<LoginEmailUnfocused>(_onEmailUnfocused);
    on<LoginPasswordUnfocused>(_onPasswordUnfocused);
    on<LoginPasswordVisibilityToggled>(_onPasswordVisibilityToggled);
    on<LoginSubmitted>(_onLoginSubmitted);
    on<LoginWithGoogleSubmitted>(_onGoogleSubmitted);
    on<ForgotPasswordRequested>(_onForgotPassword);
  }

  // ── Field changes — update value only, NO error shown yet ─────────────────
  void _onEmailChanged(LoginEmailChanged event, Emitter<LoginState> emit) {
    final error = Validators.email(event.email);
    emit(state.copyWith(
      email: event.email,
      emailError: error,
      // If field was already touched, keep showing live validation
      emailTouched: state.emailTouched ? true : null,
      status: LoginStatus.initial,
    ));
  }

  void _onPasswordChanged(
      LoginPasswordChanged event, Emitter<LoginState> emit) {
    final error = Validators.password(event.password);
    emit(state.copyWith(
      password: event.password,
      passwordError: error,
      passwordTouched: state.passwordTouched ? true : null,
      status: LoginStatus.initial,
    ));
  }

  // ── Blur events — mark field as touched → shows its error ─────────────────
  void _onEmailUnfocused(LoginEmailUnfocused event, Emitter<LoginState> emit) {
    emit(state.copyWith(
      emailTouched: true,
      emailError: Validators.email(state.email),
    ));
  }

  void _onPasswordUnfocused(
      LoginPasswordUnfocused event, Emitter<LoginState> emit) {
    emit(state.copyWith(
      passwordTouched: true,
      passwordError: Validators.password(state.password),
    ));
  }

  void _onPasswordVisibilityToggled(
      LoginPasswordVisibilityToggled event, Emitter<LoginState> emit) {
    emit(state.copyWith(isPasswordVisible: !state.isPasswordVisible));
  }

  // ── Submit — touch all fields to reveal any remaining errors ───────────────
  Future<void> _onLoginSubmitted(
      LoginSubmitted event, Emitter<LoginState> emit) async {
    final emailError    = Validators.email(event.email);
    final passwordError = Validators.password(event.password);

    // Mark both as touched so all errors become visible
    emit(state.copyWith(
      emailTouched: true,
      passwordTouched: true,
      emailError: emailError,
      passwordError: passwordError,
    ));

    if (emailError != null || passwordError != null) return;

    emit(state.copyWith(status: LoginStatus.loading, clearErrors: true));

    final result = await _loginUseCase(
      LoginParams(email: event.email, password: event.password),
    );

    result.fold(
      (failure) => emit(state.copyWith(
        status: LoginStatus.failure,
        errorMessage: failure.message,
      )),
      (user) => emit(state.copyWith(
        status: LoginStatus.success,
        user: user,
      )),
    );
  }

  Future<void> _onGoogleSubmitted(
      LoginWithGoogleSubmitted event, Emitter<LoginState> emit) async {
    emit(state.copyWith(status: LoginStatus.loading, clearErrors: true));

    final result = await _googleUseCase();

    result.fold(
      (failure) => emit(state.copyWith(
        status: LoginStatus.failure,
        errorMessage: failure.message,
      )),
      (user) => emit(state.copyWith(
        status: LoginStatus.success,
        user: user,
      )),
    );
  }

  // ── Forgot Password ───────────────────────────────────────────────────────
  Future<void> _onForgotPassword(
      ForgotPasswordRequested event, Emitter<LoginState> emit) async {
    final emailError = Validators.email(event.email);
    if (emailError != null) {
      emit(state.copyWith(
        forgotPasswordStatus: ForgotPasswordStatus.failure,
        forgotPasswordError: emailError,
      ));
      return;
    }

    emit(state.copyWith(
      forgotPasswordStatus: ForgotPasswordStatus.loading,
    ));

    try {
      await _authDataSource.sendPasswordReset(email: event.email);
      emit(state.copyWith(
        forgotPasswordStatus: ForgotPasswordStatus.sent,
      ));
    } catch (e) {
      emit(state.copyWith(
        forgotPasswordStatus: ForgotPasswordStatus.failure,
        forgotPasswordError: e.toString().contains('ServerException')
            ? e.toString()
            : 'Could not send reset email. Please try again.',
      ));
    }
  }
}
