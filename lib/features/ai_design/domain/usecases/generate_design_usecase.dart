import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/design_concept.dart';
import '../repositories/ai_design_repository.dart';

class GenerateDesignUseCase {
  final AIDesignRepository _repository;
  const GenerateDesignUseCase(this._repository);

  Future<Either<Failure, List<DesignConcept>>> call(
      GenerateDesignParams params) {
    return _repository.generateDesigns(
      imagePath: params.imagePath,
      preferredStyle: params.preferredStyle,
      maxBudget: params.maxBudget,
    );
  }
}

class GenerateDesignParams extends Equatable {
  final String imagePath;
  final DesignStyle preferredStyle;
  final double maxBudget;

  const GenerateDesignParams({
    required this.imagePath,
    required this.preferredStyle,
    required this.maxBudget,
  });

  @override
  List<Object> get props => [imagePath, preferredStyle, maxBudget];
}
