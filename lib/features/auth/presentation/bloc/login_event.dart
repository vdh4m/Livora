import 'package:equatable/equatable.dart';

abstract class LoginEvent extends Equatable {
  const LoginEvent();
  @override
  List<Object> get props => [];
}

// ── Field changes ─────────────────────────────────────────────────────────────
class LoginEmailChanged extends LoginEvent {
  final String email;
  const LoginEmailChanged(this.email);
  @override
  List<Object> get props => [email];
}

class LoginPasswordChanged extends LoginEvent {
  final String password;
  const LoginPasswordChanged(this.password);
  @override
  List<Object> get props => [password];
}

// ── Field blur (lost focus) — triggers validation display ─────────────────────
class LoginEmailUnfocused extends LoginEvent {
  const LoginEmailUnfocused();
}

class LoginPasswordUnfocused extends LoginEvent {
  const LoginPasswordUnfocused();
}

// ── UI toggles ────────────────────────────────────────────────────────────────
class LoginPasswordVisibilityToggled extends LoginEvent {
  const LoginPasswordVisibilityToggled();
}

// ── Submit ────────────────────────────────────────────────────────────────────
class LoginSubmitted extends LoginEvent {
  final String email;
  final String password;
  const LoginSubmitted({required this.email, required this.password});
  @override
  List<Object> get props => [email, password];
}

class LoginWithGoogleSubmitted extends LoginEvent {
  const LoginWithGoogleSubmitted();
}

// ── Forgot Password ───────────────────────────────────────────────────────────
class ForgotPasswordRequested extends LoginEvent {
  final String email;
  const ForgotPasswordRequested(this.email);
  @override
  List<Object> get props => [email];
}
