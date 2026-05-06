import 'package:equatable/equatable.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../auth/domain/entities/user.dart';

// ── Entity ────────────────────────────────────────────────────────────────────
class RegisterParams extends Equatable {
  final String name;
  final String email;
  final String password;
  final UserRole role;

  const RegisterParams({
    required this.name,
    required this.email,
    required this.password,
    required this.role,
  });

  @override
  List<Object> get props => [name, email, password, role];
}

enum UserRole { regular, designer }

// ── Repository (abstract) ─────────────────────────────────────────────────────
abstract class RegisterRepository {
  Future<Either<Failure, User>> register(RegisterParams params);
}

// ── Use Case ─────────────────────────────────────────────────────────────────
class RegisterUseCase {
  final RegisterRepository _repository;
  const RegisterUseCase(this._repository);

  Future<Either<Failure, User>> call(RegisterParams params) =>
      _repository.register(params);
}
