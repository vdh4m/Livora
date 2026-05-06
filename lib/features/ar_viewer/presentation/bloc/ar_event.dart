import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
// ignore: unused_import
import '../../domain/entities/ar_furniture.dart';

abstract class AREvent extends Equatable {
  const AREvent();
  @override
  List<Object?> get props => [];
}

/// Initialize AR viewer with a furniture piece to place
class ARSessionStarted extends AREvent {
  final String productId;
  final String productName;
  final String category;
  final Color initialColor;
  const ARSessionStarted({
    required this.productId,
    required this.productName,
    required this.category,
    this.initialColor = const Color(0xFF4A3828),
  });
  @override
  List<Object?> get props => [productId, productName, category];
}

/// Surface detected — ready to place model
class ARSurfaceDetected extends AREvent {
  const ARSurfaceDetected();
}

/// User tapped on detected surface — place furniture
class ARFurniturePlaced extends AREvent {
  const ARFurniturePlaced();
}

/// Move the placed model (drag gesture delta)
class ARFurnitureMoved extends AREvent {
  final double dx;
  final double dz;
  const ARFurnitureMoved({required this.dx, required this.dz});
  @override
  List<Object?> get props => [dx, dz];
}

/// Rotate model around Y axis
class ARFurnitureRotated extends AREvent {
  final double angleDelta; // degrees
  const ARFurnitureRotated(this.angleDelta);
  @override
  List<Object?> get props => [angleDelta];
}

/// Scale model up/down
class ARFurnitureScaled extends AREvent {
  final double scaleFactor;
  const ARFurnitureScaled(this.scaleFactor);
  @override
  List<Object?> get props => [scaleFactor];
}

/// Change material color
class ARFurnitureRecolored extends AREvent {
  final Color color;
  const ARFurnitureRecolored(this.color);
  @override
  List<Object?> get props => [color.value];
}

/// Take screenshot of current AR scene
class ARScreenshotRequested extends AREvent {
  const ARScreenshotRequested();
}

/// Reset — remove placed model, start over
class ARSessionReset extends AREvent {
  const ARSessionReset();
}
