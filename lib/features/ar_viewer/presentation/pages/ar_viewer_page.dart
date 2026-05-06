import 'dart:math' as math;
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:screenshot/screenshot.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../injection/injection_container.dart';
import '../bloc/ar_bloc.dart';
import '../bloc/ar_event.dart';
import '../bloc/ar_state.dart';
import '../widgets/ar_controls_overlay.dart';
import '../widgets/ar_scan_animation.dart';

class ARViewerPage extends StatelessWidget {
  final String productId;
  final String productName;
  final String category;
  final Color? initialColor;
  final String? imageUrl;

  const ARViewerPage({
    super.key,
    required this.productId,
    required this.productName,
    required this.category,
    this.initialColor,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ARBloc>()
        ..add(ARSessionStarted(
          productId: productId,
          productName: productName,
          category: category,
          initialColor: initialColor ?? const Color(0xFF4A3828),
        )),
      child: _ARViewerView(imageUrl: imageUrl),
    );
  }
}

class _ARViewerView extends StatefulWidget {
  final String? imageUrl;
  const _ARViewerView({this.imageUrl});

  @override
  State<_ARViewerView> createState() => _ARViewerViewState();
}

class _ARViewerViewState extends State<_ARViewerView>
    with TickerProviderStateMixin {
  CameraController? _cameraCtrl;
  List<CameraDescription> _cameras = [];
  bool _cameraReady = false;

  // Furniture position on screen (drag to move)
  Offset _furniturePos = const Offset(0.5, 0.65);

  // Tap to place
  bool _surfaceShown = false;

  // Scale via pinch
  double _baseScale = 1.0;

  @override
  void initState() {
    super.initState();
    _initCamera();
    // Simulate surface detection after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        context.read<ARBloc>().add(const ARSurfaceDetected());
        setState(() => _surfaceShown = true);
      }
    });
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) return;
      _cameraCtrl = CameraController(
        _cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await _cameraCtrl!.initialize();
      if (mounted) setState(() => _cameraReady = true);
    } catch (_) {
      // Camera unavailable — show dark background fallback
      if (mounted) setState(() => _cameraReady = false);
    }
  }

  @override
  void dispose() {
    _cameraCtrl?.dispose();
    super.dispose();
  }

  void _onTapPlace(TapUpDetails details, Size screenSize) {
    final state = context.read<ARBloc>().state;
    if (state.status == ARStatus.surfaceFound ||
        state.status == ARStatus.scanning) {
      // Place at tap position (normalized)
      final rx = details.localPosition.dx / screenSize.width;
      final ry = details.localPosition.dy / screenSize.height;
      setState(() => _furniturePos = Offset(rx, ry));
      context.read<ARBloc>().add(const ARFurniturePlaced());
    }
  }



  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ARBloc, ARState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.black,
          body: Screenshot(
            controller: context.read<ARBloc>().screenshotController,
            child: GestureDetector(
              onTapUp: (d) =>
                  _onTapPlace(d, MediaQuery.of(context).size),
              // Scale superset of pan — one recognizer for both move + pinch
              onScaleStart: (_) {
                _baseScale = state.furniture?.scale ?? 1.0;
              },
              onScaleUpdate: (d) {
                final size = MediaQuery.of(context).size;
                if (d.pointerCount == 1 && state.isPlaced) {
                  // 1 finger → move
                  setState(() {
                    _furniturePos = Offset(
                      (_furniturePos.dx + d.focalPointDelta.dx / size.width)
                          .clamp(0.1, 0.9),
                      (_furniturePos.dy + d.focalPointDelta.dy / size.height)
                          .clamp(0.3, 0.85),
                    );
                  });
                } else if (d.pointerCount >= 2 && state.isPlaced) {
                  // 2 fingers → scale
                  final newScale = (_baseScale * d.scale).clamp(0.3, 3.0);
                  context.read<ARBloc>().add(
                    ARFurnitureScaled(
                        newScale / (state.furniture?.scale ?? 1.0)),
                  );
                }
              },
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // ── Camera background ───────────────────────────
                  if (_cameraReady && _cameraCtrl != null)
                    CameraPreview(_cameraCtrl!)
                  else
                    _DarkRoomBackground(),

                  // ── Floor / surface grid overlay ────────────────
                  if (_surfaceShown)
                    CustomPaint(
                      painter: _FloorGridPainter(),
                    ),

                  // ── Scan animation ──────────────────────────────
                  if (state.isScanning) const ARScanAnimation(),

                  // ── Product photo OR 3D furniture painter ────────
                  if (state.isPlaced ||
                      state.status == ARStatus.screenshotTaken)
                    LayoutBuilder(
                      builder: (_, constraints) {
                        final w = constraints.maxWidth;
                        final h = constraints.maxHeight;
                        final f = state.furniture!;
                        final pos = Offset(
                          _furniturePos.dx * w,
                          _furniturePos.dy * h,
                        );
                        final imgUrl = widget.imageUrl;
                        // Show real product image if URL is available
                        if (imgUrl != null && imgUrl.startsWith('http')) {
                          final size = 180.0 * f.scale;
                          return Stack(
                            children: [
                              Positioned(
                                left: pos.dx - size / 2,
                                top: pos.dy - size,
                                child: SizedBox(
                                  width: size,
                                  height: size,
                                  child: Image.network(
                                    imgUrl,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => CustomPaint(
                                      painter: _FurniturePainter(
                                        category: f.category,
                                        color: f.color,
                                        scale: f.scale,
                                        rotationY: f.rotationY,
                                        position: pos,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }
                        return CustomPaint(
                          painter: _FurniturePainter(
                            category: f.category,
                            color: f.color,
                            scale: f.scale,
                            rotationY: f.rotationY,
                            position: pos,
                          ),
                        );
                      },
                    ),

                  // ── Shadow under furniture ──────────────────────
                  if (state.isPlaced)
                    LayoutBuilder(
                      builder: (_, c) => CustomPaint(
                        painter: _ShadowPainter(
                          position: Offset(
                            _furniturePos.dx * c.maxWidth,
                            _furniturePos.dy * c.maxHeight + 20,
                          ),
                          scale: state.furniture?.scale ?? 1.0,
                        ),
                      ),
                    ),

                  // ── AR Controls ─────────────────────────────────
                  if (state.status != ARStatus.loading &&
                      state.status != ARStatus.failure)
                    const ARControlsOverlay(),

                  // ── Error overlay ───────────────────────────────
                  if (state.status == ARStatus.failure)
                    _ErrorOverlay(
                      message: state.errorMessage ?? 'AR failed.',
                      onRetry: () => context
                          .read<ARBloc>()
                          .add(const ARSessionReset()),
                    ),

                  // ── Screenshot flash ────────────────────────────
                  if (state.status == ARStatus.screenshotTaken)
                    Container(
                      color: Colors.white.withOpacity(0.5),
                    ),

                  // ── Place hint ──────────────────────────────────
                  if (state.status == ARStatus.surfaceFound &&
                      !state.isPlaced)
                    Positioned(
                      bottom: 160,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: _PulsingDot(),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── 3D Furniture Painter ──────────────────────────────────────────────────────
class _FurniturePainter extends CustomPainter {
  final String category;
  final Color color;
  final double scale;
  final double rotationY;
  final Offset position;

  const _FurniturePainter({
    required this.category,
    required this.color,
    required this.scale,
    required this.rotationY,
    required this.position,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(position.dx, position.dy);

    // Perspective squish based on Y position (lower = more foreshortened)
    final perspectiveFactor =
        0.5 + (position.dy / size.height) * 0.5;
    canvas.scale(scale * perspectiveFactor, scale * perspectiveFactor);

    // Horizontal skew for rotation illusion
    final skew = math.sin(rotationY * math.pi / 180) * 0.3;

    switch (category.toLowerCase()) {
      case 'sofas':
        _drawSofa(canvas, color, skew);
      case 'chairs':
        _drawChair(canvas, color, skew);
      case 'tables':
        _drawTable(canvas, color, skew);
      case 'lighting':
        _drawLamp(canvas, color, skew);
      case 'storage':
        _drawShelf(canvas, color, skew);
      case 'rugs':
        _drawRug(canvas, color, skew);
      default:
        _drawSofa(canvas, color, skew);
    }

    canvas.restore();
  }

  // ── Furniture drawings ────────────────────────────────────────────────────
  void _drawSofa(Canvas canvas, Color c, double skew) {
    final body   = Paint()..color = c;
    final dark   = Paint()..color = _darken(c, 0.3);
    final bright = Paint()..color = _lighten(c, 0.15);
    final edge   = Paint()
      ..color = _darken(c, 0.5).withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    // Body (seat)
    final seat = _skewRect(-70, -8, 140, 28, skew);
    canvas.drawPath(seat, body);
    canvas.drawPath(seat, edge);

    // Back
    final back = _skewRect(-70, -38, 140, 32, skew);
    canvas.drawPath(back, dark);
    canvas.drawPath(back, edge);

    // Cushions
    for (int i = 0; i < 3; i++) {
      final cx = -60 + i * 46.0;
      final cush = _skewRect(cx, -36, 40, 30, skew);
      canvas.drawPath(cush, bright);
      canvas.drawPath(cush, edge);
    }

    // Legs
    final legPaint = Paint()
      ..color = _darken(c, 0.6)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(-60 + skew * 20, 20), Offset(-60 + skew * 20, 36), legPaint);
    canvas.drawLine(
      Offset(60 + skew * 20, 20), Offset(60 + skew * 20, 36), legPaint);

    // Armrests
    final armR = _skewRect(-80, -30, 16, 48, skew);
    final armL = _skewRect(64, -30, 16, 48, skew);
    canvas.drawPath(armR, dark);
    canvas.drawPath(armL, dark);
    canvas.drawPath(armR, edge);
    canvas.drawPath(armL, edge);
  }

  void _drawChair(Canvas canvas, Color c, double skew) {
    final body = Paint()..color = c;
    final dark = Paint()..color = _darken(c, 0.3);
    final edge = Paint()
      ..color = _darken(c, 0.5).withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    // Seat
    canvas.drawPath(_skewRect(-32, -4, 64, 24, skew), body);
    canvas.drawPath(_skewRect(-32, -4, 64, 24, skew), edge);

    // Back
    canvas.drawPath(_skewRect(-32, -38, 64, 36, skew), dark);
    canvas.drawPath(_skewRect(-32, -38, 64, 36, skew), edge);

    // Cushion
    canvas.drawPath(_skewRect(-28, -36, 56, 32, skew),
        Paint()..color = _lighten(c, 0.1));

    // Legs
    final lp = Paint()
      ..color = _darken(c, 0.5)
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final x in [-24.0, 24.0]) {
      canvas.drawLine(
          Offset(x + skew * 15, 20), Offset(x + skew * 15, 38), lp);
    }
  }

  void _drawTable(Canvas canvas, Color c, double skew) {
    final top = Paint()..color = _lighten(c, 0.1);
    final side = Paint()..color = _darken(c, 0.25);
    final edge = Paint()
      ..color = _darken(c, 0.45).withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Tabletop
    canvas.drawPath(_skewRect(-55, -12, 110, 14, skew), top);
    canvas.drawPath(_skewRect(-55, -12, 110, 14, skew), edge);

    // Tabletop side
    canvas.drawPath(_skewRect(-55, 2, 110, 6, skew), side);

    // Legs
    final lp = Paint()
      ..color = _darken(c, 0.3)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final x in [-44.0, 44.0]) {
      canvas.drawLine(Offset(x + skew * 20, 8),
          Offset(x + skew * 8, 38), lp);
    }
  }

  void _drawLamp(Canvas canvas, Color c, double skew) {
    // Glow
    canvas.drawCircle(
      Offset(skew * 10, -52),
      22,
      Paint()
        ..color = const Color(0xFFFFCC66).withOpacity(0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );

    // Shade
    final shade = Path()
      ..moveTo(-28 + skew * 5, -30)
      ..lineTo(28 + skew * 5, -30)
      ..lineTo(18 + skew * 10, -55)
      ..lineTo(-18 + skew * 10, -55)
      ..close();
    canvas.drawPath(shade, Paint()..color = c);
    canvas.drawPath(
      shade,
      Paint()
        ..color = _darken(c, 0.3).withOpacity(0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // Stem
    canvas.drawLine(
      Offset(skew * 5, -30),
      Offset(skew * 2, 20),
      Paint()
        ..color = _darken(c, 0.35)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );

    // Base
    canvas.drawOval(
      Rect.fromCenter(center: Offset(skew * 2, 22), width: 44, height: 10),
      Paint()..color = _darken(c, 0.3),
    );
  }

  void _drawShelf(Canvas canvas, Color c, double skew) {
    final body = Paint()..color = c;
    final dark = Paint()..color = _darken(c, 0.3);
    final edge = Paint()
      ..color = _darken(c, 0.5).withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Shelves
    for (int i = 0; i < 3; i++) {
      final y = -46.0 + i * 26;
      canvas.drawPath(_skewRect(-44, y, 88, 8, skew), body);
      canvas.drawPath(_skewRect(-44, y, 88, 8, skew), edge);
    }

    // Sides
    canvas.drawPath(_skewRect(-48, -46, 8, 78, skew), dark);
    canvas.drawPath(_skewRect(40, -46, 8, 78, skew), dark);
    canvas.drawPath(_skewRect(-48, -46, 8, 78, skew), edge);
    canvas.drawPath(_skewRect(40, -46, 8, 78, skew), edge);
  }

  void _drawRug(Canvas canvas, Color c, double skew) {
    // Perspective rug on floor
    final rugPath = Path()
      ..moveTo(-80 + skew * 40, 10)
      ..lineTo(80 + skew * 40, 10)
      ..lineTo(60 + skew * 5, 38)
      ..lineTo(-60 + skew * 5, 38)
      ..close();
    canvas.drawPath(rugPath, Paint()..color = c.withOpacity(0.85));

    // Pattern lines
    final patternPaint = Paint()
      ..color = _darken(c, 0.35).withOpacity(0.5)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    canvas.drawPath(rugPath, patternPaint);
    for (int i = 1; i <= 3; i++) {
      canvas.drawLine(
        Offset(-80 + i * 40 + skew * 40, 10),
        Offset(-60 + i * 30 + skew * 5, 38),
        patternPaint,
      );
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  Path _skewRect(double x, double y, double w, double h, double skew) {
    final sk = skew * 20;
    return Path()
      ..moveTo(x + sk, y)
      ..lineTo(x + w + sk, y)
      ..lineTo(x + w, y + h)
      ..lineTo(x, y + h)
      ..close();
  }

  Color _darken(Color c, double amount) {
    return Color.fromARGB(
      c.alpha,
      (c.red * (1 - amount)).round().clamp(0, 255),
      (c.green * (1 - amount)).round().clamp(0, 255),
      (c.blue * (1 - amount)).round().clamp(0, 255),
    );
  }

  Color _lighten(Color c, double amount) {
    return Color.fromARGB(
      c.alpha,
      (c.red + (255 - c.red) * amount).round().clamp(0, 255),
      (c.green + (255 - c.green) * amount).round().clamp(0, 255),
      (c.blue + (255 - c.blue) * amount).round().clamp(0, 255),
    );
  }

  @override
  bool shouldRepaint(covariant _FurniturePainter old) =>
      old.color != color ||
      old.scale != scale ||
      old.rotationY != rotationY ||
      old.position != position;
}

// ── Shadow under furniture ────────────────────────────────────────────────────
class _ShadowPainter extends CustomPainter {
  final Offset position;
  final double scale;
  const _ShadowPainter({required this.position, required this.scale});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawOval(
      Rect.fromCenter(
        center: position,
        width: 140 * scale,
        height: 20 * scale,
      ),
      Paint()
        ..color = Colors.black.withOpacity(0.28)
        ..maskFilter =
            const MaskFilter.blur(BlurStyle.normal, 12),
    );
  }

  @override
  bool shouldRepaint(covariant _ShadowPainter old) =>
      old.position != position || old.scale != scale;
}

// ── Floor grid ────────────────────────────────────────────────────────────────
class _FloorGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final cx = w / 2;
    final gridTop = h * 0.55;

    final p = Paint()
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    for (int i = 0; i <= 10; i++) {
      final t = i / 10.0;
      final y = gridTop + (h - gridTop) * t;
      final spread = w * 0.5 * t;
      canvas.drawLine(
        Offset(cx - spread, y),
        Offset(cx + spread, y),
        p..color = AppColors.bronze.withOpacity(0.06 + t * 0.08),
      );
    }
    for (int i = -5; i <= 5; i++) {
      canvas.drawLine(
        Offset(cx + i * (w * 0.10), h),
        Offset(cx + i * (w * 0.015), gridTop),
        p..color = AppColors.bronze.withOpacity(0.06),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}

// ── Dark room background (when no camera) ─────────────────────────────────────
class _DarkRoomBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0E0C0A), Color(0xFF1C1510)],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.camera_alt_outlined,
                size: 40, color: AppColors.textHint),
            const SizedBox(height: 10),
            Text(
              'Camera unavailable\nFurniture preview mode',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySm
                  .copyWith(color: AppColors.textHint),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Pulsing dot (tap hint) ────────────────────────────────────────────────────
class _PulsingDot extends StatefulWidget {
  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Container(
        width: 16 + _ctrl.value * 8,
        height: 16 + _ctrl.value * 8,
        decoration: BoxDecoration(
          color: AppColors.bronze.withOpacity(0.4 + _ctrl.value * 0.4),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.bronze.withOpacity(0.5),
              blurRadius: 12 + _ctrl.value * 8,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Error Overlay ─────────────────────────────────────────────────────────────
class _ErrorOverlay extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorOverlay({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.ink.withOpacity(0.85),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.view_in_ar_rounded,
                  size: 52, color: AppColors.textHint),
              const SizedBox(height: 16),
              Text(message,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMd),
              const SizedBox(height: 20),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      side: const BorderSide(color: AppColors.surfaceBorder),
                    ),
                    child: const Text('Go back'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: onRetry,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}