import '../entities/client_project.dart';
import '../repositories/pro_repository.dart';

class GetProjectsUseCase {
  final ProRepository _repo;
  const GetProjectsUseCase(this._repo);
  Future<List<ClientProject>> call(String userId) => _repo.getProjects(userId);
}

class CreateProjectUseCase {
  final ProRepository _repo;
  const CreateProjectUseCase(this._repo);
  Future<ClientProject> call(ClientProject project) => _repo.createProject(project);
}

class UpdateProjectUseCase {
  final ProRepository _repo;
  const UpdateProjectUseCase(this._repo);
  Future<ClientProject> call(ClientProject project) => _repo.updateProject(project);
}

class DeleteProjectUseCase {
  final ProRepository _repo;
  const DeleteProjectUseCase(this._repo);
  Future<void> call(String projectId, String userId) =>
      _repo.deleteProject(projectId, userId);
}
