import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/design_concept.dart';

abstract class AIDesignRepository {
  Future<Either<Failure, List<DesignConcept>>> generateDesigns({
    required String imagePath,
    required DesignStyle preferredStyle,
    required double maxBudget,
  });
}
