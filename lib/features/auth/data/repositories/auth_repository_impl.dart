import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  const AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
  })  : _remote = remoteDataSource,
        _local = localDataSource;

  // ── Email / Password Login ────────────────────────────────────────────────
  @override
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  }) async {
    try {
      final model = await _remote.login(email: email, password: password);
      await _local.cacheUser(model);
      return Right(model);
    } on ServerException catch (e) {
      return Left(
        e.statusCode == 401
            ? UnauthorizedFailure(e.message)
            : ServerFailure(e.message),
      );
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred.'));
    }
  }

  // ── Google Sign-In ────────────────────────────────────────────────────────
  @override
  Future<Either<Failure, User>> signInWithGoogle() async {
    try {
      final model = await _remote.signInWithGoogle();
      await _local.cacheUser(model);
      return Right(model);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('Google sign-in failed.'));
    }
  }

  // ── Get Cached User ───────────────────────────────────────────────────────
  @override
  Future<Either<Failure, User?>> getCachedUser() async {
    try {
      final user = await _local.getCachedUser();
      return Right(user);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  // ── Logout ────────────────────────────────────────────────────────────────
  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await _remote.logout();
      await _local.clearCache();
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('Logout failed.'));
    }
  }
}
