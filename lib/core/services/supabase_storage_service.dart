import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseStorageService {
  final SupabaseClient _supabase;

  SupabaseStorageService({SupabaseClient? supabase})
      : _supabase = supabase ?? Supabase.instance.client;

  /// Uploads an avatar image to Supabase Storage
  /// Returns the public URL of the uploaded image.
  Future<String> uploadAvatar({
    required String userId,
    required File imageFile,
  }) async {
    try {
      final ext = imageFile.path.split('.').last;
      final path = 'avatars/$userId/avatar_${DateTime.now().millisecondsSinceEpoch}.$ext';

      // Upload to the 'livora_storage' bucket
      await _supabase.storage.from('livora_storage').upload(
            path,
            imageFile,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
          );

      return _supabase.storage.from('livora_storage').getPublicUrl(path);
    } catch (e) {
      throw Exception('Failed to upload avatar: $e');
    }
  }

  /// Uploads a project design image
  /// Returns the public URL of the uploaded image.
  Future<String> uploadProjectDesign({
    required String userId,
    required String projectId,
    required File imageFile,
  }) async {
    try {
      final ext = imageFile.path.split('.').last;
      final path = 'projects/$userId/$projectId/design_${DateTime.now().millisecondsSinceEpoch}.$ext';

      await _supabase.storage.from('livora_storage').upload(
            path,
            imageFile,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
          );

      return _supabase.storage.from('livora_storage').getPublicUrl(path);
    } catch (e) {
      throw Exception('Failed to upload project design: $e');
    }
  }
}
