import 'package:equatable/equatable.dart';
import '../../domain/entities/design_concept.dart';

abstract class DesignGeneratorEvent extends Equatable {
  const DesignGeneratorEvent();
  @override
  List<Object?> get props => [];
}

/// User captured a room photo
class RoomImageCaptured extends DesignGeneratorEvent {
  final String imagePath;
  const RoomImageCaptured(this.imagePath);
  @override
  List<Object?> get props => [imagePath];
}

/// User selected a style on the style picker screen
class StyleSelected extends DesignGeneratorEvent {
  final DesignStyle style;
  const StyleSelected(this.style);
  @override
  List<Object?> get props => [style];
}

/// User moved the budget slider
class BudgetChanged extends DesignGeneratorEvent {
  final double budget;
  const BudgetChanged(this.budget);
  @override
  List<Object?> get props => [budget];
}

/// User tapped "Generate my designs" — triggers the OpenAI API call
class GenerateDesignRequested extends DesignGeneratorEvent {
  const GenerateDesignRequested();
}

/// User tapped "Try again" or navigated back to start
class DesignGeneratorReset extends DesignGeneratorEvent {
  const DesignGeneratorReset();
}
