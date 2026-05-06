import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/client_project_model.dart';
import '../../domain/entities/client_project.dart';

abstract class ProRemoteDataSource {
  Future<List<ClientProjectModel>> getProjects(String userId);
  Future<ClientProjectModel> createProject(ClientProject project);
  Future<ClientProjectModel> updateProject(ClientProject project);
  Future<void> deleteProject(String projectId, String userId);
}

class ProRemoteDataSourceImpl implements ProRemoteDataSource {
  final FirebaseFirestore _firestore;
  ProRemoteDataSourceImpl(this._firestore);

  CollectionReference<Map<String, dynamic>> _col(String userId) =>
      _firestore.collection('users').doc(userId).collection('projects');

  @override
  Future<List<ClientProjectModel>> getProjects(String userId) async {
    final snap = await _col(userId)
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs
        .map((d) => ClientProjectModel.fromFirestore(d))
        .toList();
  }

  @override
  Future<ClientProjectModel> createProject(ClientProject project) async {
    final model = ClientProjectModel.fromEntity(project);
    final ref = await _col(project.ownerId).add(model.toFirestore());
    final snap = await ref.get();
    return ClientProjectModel.fromFirestore(snap);
  }

  @override
  Future<ClientProjectModel> updateProject(ClientProject project) async {
    final model = ClientProjectModel.fromEntity(project);
    await _col(project.ownerId).doc(project.id).update(model.toUpdateMap());
    final snap = await _col(project.ownerId).doc(project.id).get();
    return ClientProjectModel.fromFirestore(snap);
  }

  @override
  Future<void> deleteProject(String projectId, String userId) =>
      _col(userId).doc(projectId).delete();
}
