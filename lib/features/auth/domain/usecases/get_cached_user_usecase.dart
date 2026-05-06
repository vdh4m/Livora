import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class GetCachedUserUseCase {
  final AuthRepository _repository;
  const GetCachedUserUseCase(this._repository);

  Future<Either<Failure, User?>> call() => _repository.getCachedUser();
}
