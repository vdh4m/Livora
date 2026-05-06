import 'package:equatable/equatable.dart';
import '../../domain/entities/design_concept.dart';

enum DesignGeneratorStatus {
  initial,       // Start — scan room
  roomScanned,   // Image captured — style/budget screen
  generating,    // OpenAI call in progress
  success,       // 3 concepts ready
  failure,       // Error
}

class DesignGeneratorState extends Equatable {
  final DesignGeneratorStatus status;
  final String? capturedImagePath;
  final DesignStyle selectedStyle;
  final double maxBudget;
  final List<DesignConcept> concepts;
  final String? errorMessage;
  final String loadingMessage;

  const DesignGeneratorState({
    this.status = DesignGeneratorStatus.initial,
    this.capturedImagePath,
    this.selectedStyle = DesignStyle.modern,
    this.maxBudget = 50000,
    this.concepts = const [],
    this.errorMessage,
    this.loadingMessage = 'Analyzing your room...',
  });

  bool get isGenerating => status == DesignGeneratorStatus.generating;

  DesignGeneratorState copyWith({
    DesignGeneratorStatus? status,
    String? capturedImagePath,
    DesignStyle? selectedStyle,
    double? maxBudget,
    List<DesignConcept>? concepts,
    String? errorMessage,
    String? loadingMessage,
  }) {
    return DesignGeneratorState(
      status: status ?? this.status,
      capturedImagePath: capturedImagePath ?? this.capturedImagePath,
      selectedStyle: selectedStyle ?? this.selectedStyle,
      maxBudget: maxBudget ?? this.maxBudget,
      concepts: concepts ?? this.concepts,
      errorMessage: errorMessage ?? this.errorMessage,
      loadingMessage: loadingMessage ?? this.loadingMessage,
    );
  }

  @override
  List<Object?> get props => [
        status, capturedImagePath, selectedStyle,
        maxBudget, concepts, errorMessage, loadingMessage,
      ];
}
