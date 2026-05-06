import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<void> cacheUser(UserModel user);
  Future<UserModel?> getCachedUser();
  Future<void> clearCache();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final FlutterSecureStorage _storage;
  const AuthLocalDataSourceImpl(this._storage);

  @override
  Future<void> cacheUser(UserModel user) async {
    try {
      await Future.wait([
        _storage.write(
          key: AppConstants.userKey,
          value: jsonEncode(user.toJson()),
        ),
        _storage.write(
          key: AppConstants.tokenKey,
          value: user.token,
        ),
      ]);
    } catch (e) {
      throw CacheException(message: 'Failed to cache user: $e');
    }
  }

  @override
  Future<UserModel?> getCachedUser() async {
    try {
      final jsonString = await _storage.read(key: AppConstants.userKey);
      if (jsonString == null) return null;
      return UserModel.fromJson(
        jsonDecode(jsonString) as Map<String, dynamic>,
      );
    } catch (e) {
      throw CacheException(message: 'Failed to read cached user: $e');
    }
  }

  @override
  Future<void> clearCache() async {
    try {
      await _storage.deleteAll();
    } catch (e) {
      throw CacheException(message: 'Failed to clear cache: $e');
    }
  }
}
