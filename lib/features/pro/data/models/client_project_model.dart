import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/client_project.dart';

class ClientProjectModel extends ClientProject {
  const ClientProjectModel({
    required super.id,
    required super.clientName,
    required super.roomStyle,
    required super.budget,
    super.spentBudget,
    super.savedDesignConcepts,
    super.productIds,
    super.notes,
    required super.createdAt,
    required super.ownerId,
  });

  factory ClientProjectModel.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return ClientProjectModel(
      id: doc.id,
      clientName: data['clientName'] as String? ?? '',
      roomStyle: data['roomStyle'] as String? ?? '',
      budget: (data['budget'] as num?)?.toDouble() ?? 0.0,
      spentBudget: (data['spentBudget'] as num?)?.toDouble() ?? 0.0,
      savedDesignConcepts: List<String>.from(data['savedDesignConcepts'] ?? []),
      productIds: List<String>.from(data['productIds'] ?? []),
      notes: data['notes'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      ownerId: data['ownerId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toFirestore() => {
        'clientName': clientName,
        'roomStyle': roomStyle,
        'budget': budget,
        'spentBudget': spentBudget,
        'savedDesignConcepts': savedDesignConcepts,
        'productIds': productIds,
        'notes': notes,
        'createdAt': Timestamp.fromDate(createdAt),
        'ownerId': ownerId,
      };

  /// Only the fields permitted by Firestore update rules (no createdAt/ownerId)
  Map<String, dynamic> toUpdateMap() => {
        'clientName': clientName,
        'roomStyle': roomStyle,
        'budget': budget,
        'spentBudget': spentBudget,
        'savedDesignConcepts': savedDesignConcepts,
        'productIds': productIds,
        'notes': notes,
      };

  factory ClientProjectModel.fromEntity(ClientProject e) =>
      ClientProjectModel(
        id: e.id,
        clientName: e.clientName,
        roomStyle: e.roomStyle,
        budget: e.budget,
        spentBudget: e.spentBudget,
        savedDesignConcepts: e.savedDesignConcepts,
        productIds: e.productIds,
        notes: e.notes,
        createdAt: e.createdAt,
        ownerId: e.ownerId,
      );
}
