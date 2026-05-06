import 'package:equatable/equatable.dart';
import '../../domain/entities/client_project.dart';

enum ProStatus { initial, loading, loaded, failure }

class ProState extends Equatable {
  final ProStatus status;
  final List<ClientProject> projects;
  final bool isPitchModeActive;
  final ClientProject? pitchProject; // project being presented
  final String? errorMessage;

  const ProState({
    this.status = ProStatus.initial,
    this.projects = const [],
    this.isPitchModeActive = false,
    this.pitchProject,
    this.errorMessage,
  });

  ProState copyWith({
    ProStatus? status,
    List<ClientProject>? projects,
    bool? isPitchModeActive,
    ClientProject? pitchProject,
    String? errorMessage,
  }) {
    return ProState(
      status: status ?? this.status,
      projects: projects ?? this.projects,
      isPitchModeActive: isPitchModeActive ?? this.isPitchModeActive,
      pitchProject: pitchProject ?? this.pitchProject,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props =>
      [status, projects, isPitchModeActive, pitchProject, errorMessage];
}
