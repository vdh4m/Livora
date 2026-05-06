import 'package:equatable/equatable.dart';
// ignore: unused_import
import 'package:flutter/material.dart';
import '../../domain/entities/ar_furniture.dart';

enum ARStatus {
  initial,        // Not started yet
  loading,        // Downloading 3D model
  scanning,       // Scanning for surface
  surfaceFound,   // Surface detected — tap to place
  placed,         // Model placed in scene
  screenshotTaken,
  failure,
}

class ARState extends Equatable {
  final ARStatus status;
  final ARFurniture? furniture;
  final bool surfaceDetected;
  final String? errorMessage;
  final String? screenshotPath;
  final String loadingMessage;

  const ARState({
    this.status = ARStatus.initial,
    this.furniture,
    this.surfaceDetected = false,
    this.errorMessage,
    this.screenshotPath,
    this.loadingMessage = 'Loading 3D model...',
  });

  bool get isLoading    => status == ARStatus.loading;
  bool get isScanning   => status == ARStatus.scanning;
  bool get isPlaced     => status == ARStatus.placed;
  bool get canPlace     => status == ARStatus.surfaceFound || surfaceDetected;

  ARState copyWith({
    ARStatus? status,
    ARFurniture? furniture,
    bool? surfaceDetected,
    String? errorMessage,
    String? screenshotPath,
    String? loadingMessage,
    bool clearError = false,
  }) {
    return ARState(
      status: status ?? this.status,
      furniture: furniture ?? this.furniture,
      surfaceDetected: surfaceDetected ?? this.surfaceDetected,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      screenshotPath: screenshotPath ?? this.screenshotPath,
      loadingMessage: loadingMessage ?? this.loadingMessage,
    );
  }

  @override
  List<Object?> get props => [
        status, furniture, surfaceDetected,
        errorMessage, screenshotPath, loadingMessage,
      ];
}
