import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// A furniture piece placed (or to be placed) in the AR scene.
class ARFurniture extends Equatable {
  final String id;
  final String productId;
  final String name;
  final String category;
  final String? modelUrl;        // Remote glTF/GLB URL
  final String? localModelPath;  // Cached local path
  final Color color;
  final double scale;            // 1.0 = real-world size
  final bool isPlaced;
  final double? positionX;
  final double? positionY;
  final double? positionZ;
  final double rotationY;        // Degrees around Y axis

  const ARFurniture({
    required this.id,
    required this.productId,
    required this.name,
    required this.category,
    this.modelUrl,
    this.localModelPath,
    this.color = const Color(0xFF3D2E1E),
    this.scale = 1.0,
    this.isPlaced = false,
    this.positionX,
    this.positionY,
    this.positionZ,
    this.rotationY = 0.0,
  });

  bool get hasModel =>
      modelUrl != null || localModelPath != null;

  ARFurniture copyWith({
    String? id,
    String? productId,
    String? name,
    String? category,
    String? modelUrl,
    String? localModelPath,
    Color? color,
    double? scale,
    bool? isPlaced,
    double? positionX,
    double? positionY,
    double? positionZ,
    double? rotationY,
  }) {
    return ARFurniture(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      name: name ?? this.name,
      category: category ?? this.category,
      modelUrl: modelUrl ?? this.modelUrl,
      localModelPath: localModelPath ?? this.localModelPath,
      color: color ?? this.color,
      scale: scale ?? this.scale,
      isPlaced: isPlaced ?? this.isPlaced,
      positionX: positionX ?? this.positionX,
      positionY: positionY ?? this.positionY,
      positionZ: positionZ ?? this.positionZ,
      rotationY: rotationY ?? this.rotationY,
    );
  }

  @override
  List<Object?> get props => [
        id, productId, name, category, modelUrl,
        localModelPath, color, scale, isPlaced,
        positionX, positionY, positionZ, rotationY,
      ];
}
