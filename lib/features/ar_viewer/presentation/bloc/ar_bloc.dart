import 'dart:io';
// ignore: unused_import
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import '../../domain/entities/ar_furniture.dart';
import '../../domain/usecases/ar_usecases.dart';
import 'ar_event.dart';
import 'ar_state.dart';

class ARBloc extends Bloc<AREvent, ARState> {
  final GetARModelUseCase _getModel;
  final DownloadARModelUseCase _downloadModel;
  final SaveARScreenshotUseCase _saveScreenshot;
  // ignore: unused_field
  final GetColorOptionsUseCase _getColors;
  final ScreenshotController screenshotController;

  ARBloc({
    required GetARModelUseCase getModel,
    required DownloadARModelUseCase downloadModel,
    required SaveARScreenshotUseCase saveScreenshot,
    required GetColorOptionsUseCase getColors,
  })  : _getModel = getModel,
        _downloadModel = downloadModel,
        _saveScreenshot = saveScreenshot,
        _getColors = getColors,
        screenshotController = ScreenshotController(),
        super(const ARState()) {
    on<ARSessionStarted>(_onSessionStarted);
    on<ARSurfaceDetected>(_onSurfaceDetected);
    on<ARFurniturePlaced>(_onPlaced);
    on<ARFurnitureMoved>(_onMoved);
    on<ARFurnitureRotated>(_onRotated);
    on<ARFurnitureScaled>(_onScaled);
    on<ARFurnitureRecolored>(_onRecolored);
    on<ARScreenshotRequested>(_onScreenshot);
    on<ARSessionReset>(_onReset);
  }

  // ── Session start — resolve + download model ──────────────────────────────
  Future<void> _onSessionStarted(
      ARSessionStarted event, Emitter<ARState> emit) async {
    emit(state.copyWith(
      status: ARStatus.loading,
      loadingMessage: 'Loading 3D model...',
      clearError: true,
    ));

    // Resolve model source
    final sourceResult = await _getModel(event.category);
    if (sourceResult.isLeft()) {
      emit(state.copyWith(
        status: ARStatus.failure,
        errorMessage: 'Could not load model for ${event.category}.',
      ));
      return;
    }

    final source = sourceResult.getOrElse(() =>
        throw Exception('unreachable'));

    String? localPath;

    if (source.remoteUrl != null) {
      emit(state.copyWith(loadingMessage: 'Downloading model...'));
      final dlResult = await _downloadModel(source.remoteUrl!);
      dlResult.fold(
        (_) {/* continue without local cache */},
        (path) => localPath = path,
      );
    }

    final furniture = ARFurniture(
      id: '${event.productId}_ar',
      productId: event.productId,
      name: event.productName,
      category: event.category,
      modelUrl: source.remoteUrl,
      localModelPath: localPath,
      color: event.initialColor,
      isPlaced: false,
    );

    emit(state.copyWith(
      status: ARStatus.scanning,
      furniture: furniture,
      loadingMessage: 'Scanning for surfaces...',
    ));
  }

  // ── Surface detected ──────────────────────────────────────────────────────
  void _onSurfaceDetected(
      ARSurfaceDetected event, Emitter<ARState> emit) {
    if (state.status == ARStatus.placed) return; // Already placed
    emit(state.copyWith(
      status: ARStatus.surfaceFound,
      surfaceDetected: true,
    ));
  }

  // ── Place furniture ───────────────────────────────────────────────────────
  void _onPlaced(ARFurniturePlaced event, Emitter<ARState> emit) {
    if (state.furniture == null) return;
    emit(state.copyWith(
      status: ARStatus.placed,
      furniture: state.furniture!.copyWith(
        isPlaced: true,
        positionX: 0.0,
        positionY: 0.0,
        positionZ: -1.5,
      ),
    ));
  }

  // ── Move ──────────────────────────────────────────────────────────────────
  void _onMoved(ARFurnitureMoved event, Emitter<ARState> emit) {
    if (state.furniture == null) return;
    final f = state.furniture!;
    emit(state.copyWith(
      furniture: f.copyWith(
        positionX: (f.positionX ?? 0) + event.dx,
        positionZ: (f.positionZ ?? -1.5) + event.dz,
      ),
    ));
  }

  // ── Rotate ────────────────────────────────────────────────────────────────
  void _onRotated(ARFurnitureRotated event, Emitter<ARState> emit) {
    if (state.furniture == null) return;
    emit(state.copyWith(
      furniture: state.furniture!.copyWith(
        rotationY: (state.furniture!.rotationY + event.angleDelta) % 360,
      ),
    ));
  }

  // ── Scale ─────────────────────────────────────────────────────────────────
  void _onScaled(ARFurnitureScaled event, Emitter<ARState> emit) {
    if (state.furniture == null) return;
    final newScale =
        (state.furniture!.scale * event.scaleFactor).clamp(0.3, 3.0);
    emit(state.copyWith(
      furniture: state.furniture!.copyWith(scale: newScale),
    ));
  }

  // ── Recolor ───────────────────────────────────────────────────────────────
  void _onRecolored(ARFurnitureRecolored event, Emitter<ARState> emit) {
    if (state.furniture == null) return;
    emit(state.copyWith(
      furniture: state.furniture!.copyWith(color: event.color),
    ));
  }

  // ── Screenshot ────────────────────────────────────────────────────────────
  Future<void> _onScreenshot(
      ARScreenshotRequested event, Emitter<ARState> emit) async {
    try {
      final imageBytes =
          await screenshotController.capture(pixelRatio: 2.0);
      if (imageBytes == null) return;

      final dir = await getTemporaryDirectory();
      final path =
          '${dir.path}/livora_ar_${DateTime.now().millisecondsSinceEpoch}.png';
      await File(path).writeAsBytes(imageBytes);

      await _saveScreenshot(path);

      emit(state.copyWith(
        status: ARStatus.screenshotTaken,
        screenshotPath: path,
      ));

      // Revert to placed after brief confirmation
      await Future.delayed(const Duration(seconds: 2));
      if (!isClosed) {
        emit(state.copyWith(
            status: ARStatus.placed, clearError: true));
      }
    } catch (e) {
      emit(state.copyWith(
        status: ARStatus.failure,
        errorMessage: 'Screenshot failed: $e',
      ));
    }
  }

  // ── Reset ─────────────────────────────────────────────────────────────────
  void _onReset(ARSessionReset event, Emitter<ARState> emit) {
    emit(const ARState());
  }
}
