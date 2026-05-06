import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/ar_repository.dart';

class GetARModelUseCase {
  final ARRepository _repo;
  const GetARModelUseCase(this._repo);

  Future<Either<Failure, ARModelSource>> call(String category) =>
      _repo.getModelSource(category);
}

class DownloadARModelUseCase {
  final ARRepository _repo;
  const DownloadARModelUseCase(this._repo);

  Future<Either<Failure, String>> call(String remoteUrl) =>
      _repo.downloadModel(remoteUrl);
}

class SaveARScreenshotUseCase {
  final ARRepository _repo;
  const SaveARScreenshotUseCase(this._repo);

  Future<Either<Failure, void>> call(String filePath) =>
      _repo.saveScreenshot(filePath);
}

class GetColorOptionsUseCase {
  final ARRepository _repo;
  const GetColorOptionsUseCase(this._repo);

  List<Color> call(String category) => _repo.getColorOptions(category);
}
