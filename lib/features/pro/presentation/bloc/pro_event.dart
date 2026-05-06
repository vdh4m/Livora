import 'package:equatable/equatable.dart';
import '../../domain/entities/client_project.dart';

abstract class ProEvent extends Equatable {
  const ProEvent();
  @override
  List<Object?> get props => [];
}

class ProStarted extends ProEvent {
  final String userId;
  const ProStarted(this.userId);
  @override
  List<Object?> get props => [userId];
}

class ProProjectCreated extends ProEvent {
  final ClientProject project;
  const ProProjectCreated(this.project);
  @override
  List<Object?> get props => [project];
}

class ProProjectUpdated extends ProEvent {
  final ClientProject project;
  const ProProjectUpdated(this.project);
  @override
  List<Object?> get props => [project];
}

class ProProjectDeleted extends ProEvent {
  final String projectId;
  final String userId;
  const ProProjectDeleted(this.projectId, this.userId);
  @override
  List<Object?> get props => [projectId, userId];
}

class ProPitchModeToggled extends ProEvent {
  final ClientProject? project;
  const ProPitchModeToggled({this.project});
  @override
  List<Object?> get props => [project];
}
