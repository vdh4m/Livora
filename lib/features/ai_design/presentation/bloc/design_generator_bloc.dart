import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/generate_design_usecase.dart';
import 'design_generator_event.dart';
import 'design_generator_state.dart';

class DesignGeneratorBloc
    extends Bloc<DesignGeneratorEvent, DesignGeneratorState> {
  final GenerateDesignUseCase _generateDesign;

  DesignGeneratorBloc({required GenerateDesignUseCase generateDesign})
      : _generateDesign = generateDesign,
        super(const DesignGeneratorState()) {
    on<RoomImageCaptured>(_onImageCaptured);
    on<StyleSelected>(_onStyleSelected);
    on<BudgetChanged>(_onBudgetChanged);
    on<GenerateDesignRequested>(_onGenerateRequested);
    on<DesignGeneratorReset>(_onReset);
  }

  void _onImageCaptured(
      RoomImageCaptured event, Emitter<DesignGeneratorState> emit) {
    emit(state.copyWith(
      status: DesignGeneratorStatus.roomScanned,
      capturedImagePath: event.imagePath,
    ));
  }

  void _onStyleSelected(
      StyleSelected event, Emitter<DesignGeneratorState> emit) {
    emit(state.copyWith(selectedStyle: event.style));
  }

  void _onBudgetChanged(
      BudgetChanged event, Emitter<DesignGeneratorState> emit) {
    emit(state.copyWith(maxBudget: event.budget));
  }

  Future<void> _onGenerateRequested(
    GenerateDesignRequested event,
    Emitter<DesignGeneratorState> emit,
  ) async {
    if (state.capturedImagePath == null) return;

    // Step-by-step loading messages — keeps user engaged
    emit(state.copyWith(
      status: DesignGeneratorStatus.generating,
      loadingMessage: 'Analyzing your room...',
    ));

    await Future.delayed(const Duration(seconds: 2));
    if (isClosed) return;
    emit(state.copyWith(
        loadingMessage: 'Detecting furniture & dimensions...'));

    await Future.delayed(const Duration(seconds: 2));
    if (isClosed) return;
    emit(state.copyWith(loadingMessage: 'Crafting 3 unique designs...'));

    await Future.delayed(const Duration(seconds: 2));
    if (isClosed) return;
    emit(state.copyWith(loadingMessage: 'Matching products to budget...'));

    final result = await _generateDesign(
      GenerateDesignParams(
        imagePath: state.capturedImagePath!,
        preferredStyle: state.selectedStyle,
        maxBudget: state.maxBudget,
      ),
    );

    result.fold(
      (failure) => emit(state.copyWith(
        status: DesignGeneratorStatus.failure,
        errorMessage: failure.message,
      )),
      (concepts) => emit(state.copyWith(
        status: DesignGeneratorStatus.success,
        concepts: concepts,
      )),
    );
  }

  void _onReset(
      DesignGeneratorReset event, Emitter<DesignGeneratorState> emit) {
    emit(const DesignGeneratorState());
  }
}
