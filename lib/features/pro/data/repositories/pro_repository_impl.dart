import '../../domain/entities/client_project.dart';
import '../../domain/repositories/pro_repository.dart';
import '../datasources/pro_remote_datasource.dart';

class ProRepositoryImpl implements ProRepository {
  final ProRemoteDataSource _remote;
  const ProRepositoryImpl(this._remote);

  @override
  Future<List<ClientProject>> getProjects(String userId) =>
      _remote.getProjects(userId);

  @override
  Future<ClientProject> createProject(ClientProject project) =>
      _remote.createProject(project);

  @override
  Future<ClientProject> updateProject(ClientProject project) =>
      _remote.updateProject(project);

  @override
  Future<void> deleteProject(String projectId, String userId) =>
      _remote.deleteProject(projectId, userId);
}
