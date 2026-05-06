import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:google_sign_in/google_sign_in.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/firebase_auth_exceptions.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login({
    required String email,
    required String password,
  });

  Future<UserModel> signInWithGoogle();

  Future<void> logout();

  Future<void> sendPasswordReset({required String email});

  fb.User? get currentFirebaseUser;
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final fb.FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  AuthRemoteDataSourceImpl({
    required fb.FirebaseAuth auth,
    required GoogleSignIn googleSignIn,
  })  : _auth = auth,
        _googleSignIn = googleSignIn;

  // ── Email / Password Login ────────────────────────────────────────────────
  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final fbUser = credential.user;
      if (fbUser == null) {
        throw const ServerException(message: 'Login failed. Please try again.');
      }

      final token = await fbUser.getIdToken() ?? '';
      return UserModel(
        id: fbUser.uid,
        email: fbUser.email ?? email,
        name: fbUser.displayName,
        avatarUrl: fbUser.photoURL,
        token: token,
      );
    } on fb.FirebaseAuthException catch (e) {
      throw ServerException(
        message: FirebaseAuthExceptions.fromCode(e.code),
        statusCode: 401,
      );
    } catch (e) {
      throw ServerException(message: 'Login failed: ${e.toString()}');
    }
  }

  // ── Google Sign-In ────────────────────────────────────────────────────────
  @override
  Future<UserModel> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw const ServerException(message: 'Google sign-in was cancelled.');
      }

      final googleAuth = await googleUser.authentication;
      final credential = fb.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final fbUser = userCredential.user!;
      final token = await fbUser.getIdToken() ?? '';

      return UserModel(
        id: fbUser.uid,
        email: fbUser.email ?? '',
        name: fbUser.displayName,
        avatarUrl: fbUser.photoURL,
        token: token,
      );
    } on fb.FirebaseAuthException catch (e) {
      throw ServerException(
        message: FirebaseAuthExceptions.fromCode(e.code),
      );
    } catch (e) {
      throw ServerException(message: 'Google sign-in failed: ${e.toString()}');
    }
  }

  // ── Password Reset ───────────────────────────────────────────────────────
  @override
  Future<void> sendPasswordReset({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on fb.FirebaseAuthException catch (e) {
      throw ServerException(
        message: FirebaseAuthExceptions.fromCode(e.code),
      );
    }
  }

  // ── Logout ────────────────────────────────────────────────────────────────
  @override
  Future<void> logout() async {
    await Future.wait([
      _auth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }

  @override
  fb.User? get currentFirebaseUser => _auth.currentUser;
}

