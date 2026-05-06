import 'package:equatable/equatable.dart';

enum UserRole { user, designer }

class ClientProject extends Equatable {
  final String id;
  final String clientName;
  final String roomStyle;
  final double budget;
  final double spentBudget;
  final List<String> savedDesignConcepts; // image URLs
  final List<String> productIds;
  final String notes;
  final DateTime createdAt;
  final String ownerId;

  const ClientProject({
    required this.id,
    required this.clientName,
    required this.roomStyle,
    required this.budget,
    this.spentBudget = 0,
    this.savedDesignConcepts = const [],
    this.productIds = const [],
    this.notes = '',
    required this.createdAt,
    required this.ownerId,
  });

  ClientProject copyWith({
    String? id,
    String? clientName,
    String? roomStyle,
    double? budget,
    double? spentBudget,
    List<String>? savedDesignConcepts,
    List<String>? productIds,
    String? notes,
    DateTime? createdAt,
    String? ownerId,
  }) {
    return ClientProject(
      id: id ?? this.id,
      clientName: clientName ?? this.clientName,
      roomStyle: roomStyle ?? this.roomStyle,
      budget: budget ?? this.budget,
      spentBudget: spentBudget ?? this.spentBudget,
      savedDesignConcepts: savedDesignConcepts ?? this.savedDesignConcepts,
      productIds: productIds ?? this.productIds,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      ownerId: ownerId ?? this.ownerId,
    );
  }

  double get budgetUsedPercent =>
      budget > 0 ? (spentBudget / budget).clamp(0.0, 1.0) : 0.0;

  @override
  List<Object?> get props => [
        id, clientName, roomStyle, budget, ownerId,
        spentBudget, productIds, savedDesignConcepts, notes,
      ];
}
