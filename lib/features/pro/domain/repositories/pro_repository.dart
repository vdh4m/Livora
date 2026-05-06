import '../entities/client_project.dart';

abstract class ProRepository {
  Future<List<ClientProject>> getProjects(String userId);
  Future<ClientProject> createProject(ClientProject project);
  Future<ClientProject> updateProject(ClientProject project);
  Future<void> deleteProject(String projectId, String userId);
}
