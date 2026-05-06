import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/validators.dart';
import '../../../auth/domain/entities/user.dart';
import '../../domain/usecases/register_usecase.dart';

// ── Events ────────────────────────────────────────────────────────────────────
abstract class RegisterEvent extends Equatable {
  const RegisterEvent();
  @override
  List<Object> get props => [];
}

class RegisterNameChanged extends RegisterEvent {
  final String name;
  const RegisterNameChanged(this.name);
  @override
  List<Object> get props => [name];
}

class RegisterEmailChanged extends RegisterEvent {
  final String email;
  const RegisterEmailChanged(this.email);
  @override
  List<Object> get props => [email];
}

class RegisterPasswordChanged extends RegisterEvent {
  final String password;
  const RegisterPasswordChanged(this.password);
  @override
  List<Object> get props => [password];
}

class RegisterPasswordVisibilityToggled extends RegisterEvent {
  const RegisterPasswordVisibilityToggled();
}

class RegisterRoleChanged extends RegisterEvent {
  final UserRole role;
  const RegisterRoleChanged(this.role);
  @override
  List<Object> get props => [role];
}

class RegisterNameUnfocused extends RegisterEvent {
  const RegisterNameUnfocused();
}
class RegisterEmailUnfocused extends RegisterEvent {
  const RegisterEmailUnfocused();
}
class RegisterPasswordUnfocused extends RegisterEvent {
  const RegisterPasswordUnfocused();
}

class RegisterSubmitted extends RegisterEvent {
  const RegisterSubmitted();
}

// ── State ─────────────────────────────────────────────────────────────────────
enum RegisterStatus { initial, loading, success, failure }

class RegisterState extends Equatable {
  final RegisterStatus status;
  final String name;
  final String email;
  final String password;
  final UserRole role;
  final bool isPasswordVisible;
  final String? nameError;
  final String? emailError;
  final String? passwordError;
  final String? errorMessage;
  final User? user;

  final bool nameTouched;
  final bool emailTouched;
  final bool passwordTouched;

  const RegisterState({
    this.status = RegisterStatus.initial,
    this.name = '',
    this.email = '',
    this.password = '',
    this.role = UserRole.regular,
    this.isPasswordVisible = false,
    this.nameTouched = false,
    this.emailTouched = false,
    this.passwordTouched = false,
    this.nameError,
    this.emailError,
    this.passwordError,
    this.errorMessage,
    this.user,
  });

  bool get isLoading => status == RegisterStatus.loading;

  String? get visibleNameError     => nameTouched     ? nameError     : null;
  String? get visibleEmailError    => emailTouched    ? emailError    : null;
  String? get visiblePasswordError => passwordTouched ? passwordError : null;

  // Button is enabled when all fields are filled.
  // Actual validation errors are shown on blur/submit.
  bool get isFormValid =>
      name.trim().isNotEmpty &&
      email.trim().isNotEmpty &&
      password.isNotEmpty;

  RegisterState copyWith({
    RegisterStatus? status,
    String? name,
    String? email,
    String? password,
    UserRole? role,
    bool? isPasswordVisible,
    String? nameError,
    String? emailError,
    String? passwordError,
    String? errorMessage,
    User? user,
    bool? nameTouched,
    bool? emailTouched,
    bool? passwordTouched,
    bool clearErrors = false,
  }) {
    return RegisterState(
      status: status ?? this.status,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
      nameTouched: nameTouched ?? this.nameTouched,
      emailTouched: emailTouched ?? this.emailTouched,
      passwordTouched: passwordTouched ?? this.passwordTouched,
      nameError: clearErrors ? null : (nameError ?? this.nameError),
      emailError: clearErrors ? null : (emailError ?? this.emailError),
      passwordError: clearErrors ? null : (passwordError ?? this.passwordError),
      errorMessage: clearErrors ? null : (errorMessage ?? this.errorMessage),
      user: user ?? this.user,
    );
  }

  @override
  List<Object?> get props => [
        status, name, email, password, role, isPasswordVisible,
        nameTouched, emailTouched, passwordTouched,
        nameError, emailError, passwordError, errorMessage, user,
      ];
}

// ── BLoC ──────────────────────────────────────────────────────────────────────
class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  final RegisterUseCase _registerUseCase;

  RegisterBloc({required RegisterUseCase registerUseCase})
      : _registerUseCase = registerUseCase,
        super(const RegisterState()) {
    on<RegisterNameChanged>(_onNameChanged);
    on<RegisterEmailChanged>(_onEmailChanged);
    on<RegisterPasswordChanged>(_onPasswordChanged);
    on<RegisterPasswordVisibilityToggled>(_onPasswordVisibilityToggled);
    on<RegisterRoleChanged>(_onRoleChanged);
    on<RegisterNameUnfocused>(_onNameUnfocused);
    on<RegisterEmailUnfocused>(_onEmailUnfocused);
    on<RegisterPasswordUnfocused>(_onPasswordUnfocused);
    on<RegisterSubmitted>(_onSubmitted);
  }

  void _onNameChanged(RegisterNameChanged e, Emitter<RegisterState> emit) {
    emit(state.copyWith(
      name: e.name,
      nameError: Validators.name(e.name),
      status: RegisterStatus.initial,
    ));
  }

  void _onEmailChanged(RegisterEmailChanged e, Emitter<RegisterState> emit) {
    emit(state.copyWith(
      email: e.email,
      emailError: Validators.email(e.email),
      status: RegisterStatus.initial,
    ));
  }

  void _onPasswordChanged(
      RegisterPasswordChanged e, Emitter<RegisterState> emit) {
    emit(state.copyWith(
      password: e.password,
      passwordError: Validators.password(e.password),
      status: RegisterStatus.initial,
    ));
  }

  void _onPasswordVisibilityToggled(
      RegisterPasswordVisibilityToggled e, Emitter<RegisterState> emit) {
    emit(state.copyWith(isPasswordVisible: !state.isPasswordVisible));
  }

  void _onRoleChanged(RegisterRoleChanged e, Emitter<RegisterState> emit) {
    emit(state.copyWith(role: e.role));
  }

  void _onNameUnfocused(RegisterNameUnfocused e, Emitter<RegisterState> emit) {
    emit(state.copyWith(nameTouched: true, nameError: Validators.name(state.name)));
  }

  void _onEmailUnfocused(RegisterEmailUnfocused e, Emitter<RegisterState> emit) {
    emit(state.copyWith(emailTouched: true, emailError: Validators.email(state.email)));
  }

  void _onPasswordUnfocused(RegisterPasswordUnfocused e, Emitter<RegisterState> emit) {
    emit(state.copyWith(passwordTouched: true, passwordError: Validators.password(state.password)));
  }

  Future<void> _onSubmitted(
      RegisterSubmitted e, Emitter<RegisterState> emit) async {
    final nameError = Validators.name(state.name);
    final emailError = Validators.email(state.email);
    final passwordError = Validators.password(state.password);

    emit(state.copyWith(
      nameTouched: true,
      emailTouched: true,
      passwordTouched: true,
      nameError: nameError,
      emailError: emailError,
      passwordError: passwordError,
    ));

    if (nameError != null || emailError != null || passwordError != null) return;

    emit(state.copyWith(status: RegisterStatus.loading, clearErrors: true));

    final result = await _registerUseCase(
      RegisterParams(
        name: state.name.trim(),
        email: state.email.trim(),
        password: state.password,
        role: state.role,
      ),
    );

    result.fold(
      (failure) => emit(state.copyWith(
        status: RegisterStatus.failure,
        errorMessage: failure.message,
      )),
      (user) => emit(state.copyWith(
        status: RegisterStatus.success,
        user: user,
      )),
    );
  }
}
