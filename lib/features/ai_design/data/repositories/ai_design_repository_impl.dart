import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/design_concept.dart';
import '../../domain/repositories/ai_design_repository.dart';
import '../datasources/ai_design_remote_datasource.dart';

class AIDesignRepositoryImpl implements AIDesignRepository {
  final AIDesignRemoteDataSource _remote;
  const AIDesignRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, List<DesignConcept>>> generateDesigns({
    required String imagePath,
    required DesignStyle preferredStyle,
    required double maxBudget,
  }) async {
    try {
      final concepts = await _remote.generateDesigns(
        imagePath: imagePath,
        preferredStyle: preferredStyle,
        maxBudget: maxBudget,
      );
      return Right(concepts);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(
          ServerFailure('Failed to generate designs. Please try again.'));
    }
  }
}
