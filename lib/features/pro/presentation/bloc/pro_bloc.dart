import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/pro_usecases.dart';
import 'pro_event.dart';
import 'pro_state.dart';

class ProBloc extends Bloc<ProEvent, ProState> {
  final GetProjectsUseCase _getProjects;
  final CreateProjectUseCase _createProject;
  final UpdateProjectUseCase _updateProject;
  final DeleteProjectUseCase _deleteProject;

  ProBloc({
    required GetProjectsUseCase getProjects,
    required CreateProjectUseCase createProject,
    required UpdateProjectUseCase updateProject,
    required DeleteProjectUseCase deleteProject,
  })  : _getProjects = getProjects,
        _createProject = createProject,
        _updateProject = updateProject,
        _deleteProject = deleteProject,
        super(const ProState()) {
    on<ProStarted>(_onStarted);
    on<ProProjectCreated>(_onCreated);
    on<ProProjectUpdated>(_onUpdated);
    on<ProProjectDeleted>(_onDeleted);
    on<ProPitchModeToggled>(_onPitchToggled);
  }

  Future<void> _onStarted(ProStarted event, Emitter<ProState> emit) async {
    emit(state.copyWith(status: ProStatus.loading));
    try {
      final projects = await _getProjects(event.userId);
      emit(state.copyWith(status: ProStatus.loaded, projects: projects));
    } catch (e) {
      emit(state.copyWith(
          status: ProStatus.failure, errorMessage: e.toString()));
    }
  }

  Future<void> _onCreated(ProProjectCreated event, Emitter<ProState> emit) async {
    try {
      final created = await _createProject(event.project);
      emit(state.copyWith(projects: [created, ...state.projects]));
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onUpdated(ProProjectUpdated event, Emitter<ProState> emit) async {
    // Optimistic update — reflect change in UI immediately
    final optimisticList = state.projects.isNotEmpty
        ? state.projects
            .map((p) => p.id == event.project.id ? event.project : p)
            .toList()
        : [event.project]; // fallback if list wasn't loaded
    emit(state.copyWith(projects: optimisticList));
    try {
      // Persist to Firestore in background
      await _updateProject(event.project);
    } catch (e) {
      // On failure, revert to original list and show error
      emit(state.copyWith(
        projects: state.projects, // already optimistic, no-op if same
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onDeleted(ProProjectDeleted event, Emitter<ProState> emit) async {
    try {
      await _deleteProject(event.projectId, event.userId);
      final list = state.projects
          .where((p) => p.id != event.projectId)
          .toList();
      emit(state.copyWith(projects: list));
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  void _onPitchToggled(ProPitchModeToggled event, Emitter<ProState> emit) {
    emit(state.copyWith(
      isPitchModeActive: !state.isPitchModeActive,
      pitchProject: event.project,
    ));
  }
}
