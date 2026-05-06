import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:dartz/dartz.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/errors/firebase_auth_exceptions.dart';
import '../../../auth/data/datasources/auth_local_data_source.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../auth/domain/entities/user.dart';
import '../../domain/usecases/register_usecase.dart';

// ── Remote Data Source ────────────────────────────────────────────────────────
abstract class RegisterRemoteDataSource {
  Future<UserModel> register(RegisterParams params);
}

class RegisterRemoteDataSourceImpl implements RegisterRemoteDataSource {
  final fb.FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  RegisterRemoteDataSourceImpl({
    required fb.FirebaseAuth auth,
    required FirebaseFirestore firestore,
  })  : _auth = auth,
        _firestore = firestore;

  @override
  Future<UserModel> register(RegisterParams params) async {
    try {
      // 1. Create Firebase Auth user
      final credential = await _auth.createUserWithEmailAndPassword(
        email: params.email.trim(),
        password: params.password,
      );

      final fbUser = credential.user!;

      // 2. Update display name
      await fbUser.updateDisplayName(params.name.trim());
      await fbUser.reload();

      // 3. Save extra profile data to Firestore
      await _firestore.collection('users').doc(fbUser.uid).set({
        'id': fbUser.uid,
        'name': params.name.trim(),
        'email': params.email.trim(),
        'role': params.role.name,
        'avatar_url': null,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      });

      final token = await fbUser.getIdToken() ?? '';

      return UserModel(
        id: fbUser.uid,
        email: fbUser.email ?? params.email,
        name: params.name.trim(),
        avatarUrl: null,
        token: token,
      );
    } on fb.FirebaseAuthException catch (e) {
      throw ServerException(
        message: FirebaseAuthExceptions.fromCode(e.code),
        statusCode: e.code == 'email-already-in-use' ? 409 : 400,
      );
    } catch (e) {
      throw ServerException(message: 'Registration failed: ${e.toString()}');
    }
  }
}

// ── Repository Implementation ─────────────────────────────────────────────────
class RegisterRepositoryImpl implements RegisterRepository {
  final RegisterRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  const RegisterRepositoryImpl({
    required RegisterRemoteDataSource remote,
    required AuthLocalDataSource local,
  })  : _remote = remote,
        _local = local;

  @override
  Future<Either<Failure, User>> register(RegisterParams params) async {
    try {
      final model = await _remote.register(params);
      await _local.cacheUser(model);
      return Right(model);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('An unexpected error occurred.'));
    }
  }
}
