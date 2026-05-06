import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import '../../../../core/errors/failures.dart';
// ignore: unused_import
import '../entities/ar_furniture.dart';

/// Maps a product category to its 3D model info
class ARModelSource {
  final String category;
  final String? remoteUrl;   // https:// URL to a .glb file
  final String? assetPath;   // Local asset path e.g. 'assets/models/sofa.glb'

  const ARModelSource({
    required this.category,
    this.remoteUrl,
    this.assetPath,
  });
}

abstract class ARRepository {
  /// Resolve the 3D model URL / asset for a given product category
  Future<Either<Failure, ARModelSource>> getModelSource(String category);

  /// Download and cache a remote GLB model, return local file path
  Future<Either<Failure, String>> downloadModel(String remoteUrl);

  /// Save a screenshot to the device gallery
  Future<Either<Failure, void>> saveScreenshot(String filePath);

  /// Predefined color options for a furniture piece
  List<Color> getColorOptions(String category);
}
