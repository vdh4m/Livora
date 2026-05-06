import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/repositories/ar_repository.dart';

class ARRepositoryImpl implements ARRepository {
  final Dio _dio;
  ARRepositoryImpl(this._dio);

  // ── Model catalogue ───────────────────────────────────────────────────────
  // In production, fetch these URLs from Firestore.
  // For now, we map each category to a free public glTF sample.
  // Replace with your own hosted .glb models.
  static const _modelCatalogue = <String, String>{
    'Sofas':    'https://modelviewer.dev/shared-assets/models/Astronaut.glb',
    'Chairs':   'https://modelviewer.dev/shared-assets/models/Astronaut.glb',
    'Tables':   'https://modelviewer.dev/shared-assets/models/Astronaut.glb',
    'Lighting': 'https://modelviewer.dev/shared-assets/models/Astronaut.glb',
    'Storage':  'https://modelviewer.dev/shared-assets/models/Astronaut.glb',
    'Rugs':     'https://modelviewer.dev/shared-assets/models/Astronaut.glb',
    'default':  'https://modelviewer.dev/shared-assets/models/Astronaut.glb',
  };

  // Color palettes per category
  static const _colorOptions = <String, List<Color>>{
    'Sofas': [
      Color(0xFF4A3828), Color(0xFF2C2C2C), Color(0xFFF5F5F0),
      Color(0xFF1C3A4A), Color(0xFF8B4513), Color(0xFFD4C5A9),
    ],
    'Chairs': [
      Color(0xFF4A3828), Color(0xFF1C3A4A), Color(0xFF5C3D5E),
      Color(0xFFF5EDD8), Color(0xFF2C2C2C), Color(0xFFD4A060),
    ],
    'default': [
      Color(0xFF4A3828), Color(0xFF2C2C2C), Color(0xFFF5F5F0),
      Color(0xFF1C3A4A), Color(0xFFD4C5A9), Color(0xFF5C3D5E),
    ],
  };

  @override
  Future<Either<Failure, ARModelSource>> getModelSource(
      String category) async {
    final url = _modelCatalogue[category] ?? _modelCatalogue['default']!;
    return Right(ARModelSource(category: category, remoteUrl: url));
  }

  @override
  Future<Either<Failure, String>> downloadModel(String remoteUrl) async {
    try {
      final cacheDir = await getTemporaryDirectory();
      final fileName =
          'ar_model_${remoteUrl.hashCode.abs()}.glb';
      final localPath = '${cacheDir.path}/$fileName';

      // Return cached version if it exists
      final file = File(localPath);
      if (await file.exists()) return Right(localPath);

      // Download
      await _dio.download(remoteUrl, localPath);
      return Right(localPath);
    } catch (e) {
      return Left(ServerFailure('Failed to download 3D model: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> saveScreenshot(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return const Left(
            ServerFailure('Screenshot file not found.'));
      }
      // In production use `image_gallery_saver` or `gal` package.
      // For now just verify the file exists.
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure('Failed to save screenshot: $e'));
    }
  }

  @override
  List<Color> getColorOptions(String category) =>
      _colorOptions[category] ?? _colorOptions['default']!;
}
