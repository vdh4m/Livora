import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
// ignore: unused_import
import 'dart:math' as math;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../bloc/design_generator_bloc.dart';
import '../bloc/design_generator_event.dart';
import '../bloc/design_generator_state.dart';
import 'style_picker_page.dart';

class RoomScanPage extends StatefulWidget {
  const RoomScanPage({super.key});

  @override
  State<RoomScanPage> createState() => _RoomScanPageState();
}

class _RoomScanPageState extends State<RoomScanPage>
    with TickerProviderStateMixin {
  late final AnimationController _scanCtrl;
  late final AnimationController _pulseCtrl;
  late final Animation<double> _scanAnim;
  late final Animation<double> _pulseAnim;
  bool _isCapturing = false;

  @override
  void initState() {
    super.initState();
    _scanCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();

    _scanAnim = CurvedAnimation(parent: _scanCtrl, curve: Curves.easeInOut);
    _pulseAnim = CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _scanCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _captureFromCamera() async {
    setState(() => _isCapturing = true);
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        preferredCameraDevice: CameraDevice.rear,
      );
      if (image != null && mounted) {
        context.read<DesignGeneratorBloc>()
            .add(RoomImageCaptured(image.path));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Camera access denied. Please enable it in settings.',
              style: AppTextStyles.bodyMd
                  .copyWith(color: AppColors.textPrimary),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (image != null && mounted) {
        context.read<DesignGeneratorBloc>()
            .add(RoomImageCaptured(image.path));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not access gallery.',
                style: AppTextStyles.bodyMd
                    .copyWith(color: AppColors.textPrimary)),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DesignGeneratorBloc, DesignGeneratorState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == DesignGeneratorStatus.roomScanned) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<DesignGeneratorBloc>(),
                child: const StylePickerPage(),
              ),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.ink,
        body: SafeArea(
          child: Column(
            children: [
              // ── App bar ────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.surfaceBorder),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new_rounded,
                            size: 16, color: AppColors.textSecondary),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Scan Your Room',
                            style: AppTextStyles.displayMd
                                .copyWith(fontSize: 18)),
                        Text('AI will design it for you',
                            style: AppTextStyles.bodyMd
                                .copyWith(fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ── Scan viewfinder ───────────────────────────────────
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_scanAnim, _pulseAnim]),
                    builder: (_, __) => _ScanViewfinder(
                      scanProgress: _scanAnim.value,
                      pulseProgress: _pulseAnim.value,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // ── Tips ──────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: const [
                    _TipChip(icon: Icons.light_mode_outlined,
                        text: 'Good lighting'),
                    SizedBox(width: 8),
                    _TipChip(icon: Icons.panorama_outlined,
                        text: 'Wide angle'),
                    SizedBox(width: 8),
                    _TipChip(icon: Icons.straighten_outlined,
                        text: 'Show walls'),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ── Action buttons ────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
                child: Column(
                  children: [
                    // Main capture button
                    GestureDetector(
                      onTap: _isCapturing ? null : _captureFromCamera,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 56,
                        decoration: BoxDecoration(
                          color: _isCapturing
                              ? AppColors.surfaceBorder
                              : AppColors.bronze,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: _isCapturing
                              ? const SizedBox(
                                  width: 22, height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.textSecondary,
                                  ))
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.camera_alt_rounded,
                                        color: AppColors.ink, size: 20),
                                    const SizedBox(width: 10),
                                    Text('Take Photo',
                                        style: AppTextStyles.button),
                                  ],
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Gallery option
                    GestureDetector(
                      onTap: _pickFromGallery,
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(16),
                          border:
                              Border.all(color: AppColors.surfaceBorder),
                        ),
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.photo_library_outlined,
                                  color: AppColors.textSecondary, size: 18),
                              const SizedBox(width: 8),
                              Text('Choose from Gallery',
                                  style: AppTextStyles.labelLg.copyWith(
                                      color: AppColors.textSecondary,
                                      fontSize: 14)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Scan Viewfinder ───────────────────────────────────────────────────────────
class _ScanViewfinder extends StatelessWidget {
  final double scanProgress;
  final double pulseProgress;

  const _ScanViewfinder({
    required this.scanProgress,
    required this.pulseProgress,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ViewfinderPainter(
        scanProgress: scanProgress,
        pulseProgress: pulseProgress,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.inkMid,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.surfaceBorder,
            width: 1,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.document_scanner_outlined,
                size: 48,
                color: AppColors.bronze.withOpacity(0.4),
              ),
              const SizedBox(height: 12),
              Text(
                'Point camera at your room',
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ViewfinderPainter extends CustomPainter {
  final double scanProgress;
  final double pulseProgress;

  const _ViewfinderPainter({
    required this.scanProgress,
    required this.pulseProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    // ignore: unused_local_variable
    final borderR = 20.0;
    final pad = 16.0;

    // Scan laser line
    final beamY = pad + (h - pad * 2) * scanProgress;
    canvas.drawLine(
      Offset(pad, beamY),
      Offset(w - pad, beamY),
      Paint()
        ..color = AppColors.bronzeLight.withOpacity(0.7)
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );
    // Beam glow
    canvas.drawLine(
      Offset(pad, beamY),
      Offset(w - pad, beamY),
      Paint()
        ..color = AppColors.bronze.withOpacity(0.2)
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round,
    );

    // Corner brackets
    final corners = [
      [pad, pad, 1.0, 1.0],
      [w - pad, pad, -1.0, 1.0],
      [pad, h - pad, 1.0, -1.0],
      [w - pad, h - pad, -1.0, -1.0],
    ];
    final bracketPaint = Paint()
      ..color = AppColors.bronze.withOpacity(0.85)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    const bracketLen = 22.0;
    for (final c in corners) {
      final ox = c[0], oy = c[1], dx = c[2], dy = c[3];
      canvas.drawLine(
          Offset(ox, oy), Offset(ox + dx * bracketLen, oy), bracketPaint);
      canvas.drawLine(
          Offset(ox, oy), Offset(ox, oy + dy * bracketLen), bracketPaint);
    }

    // Dot grid overlay (light)
    final dotPaint = Paint()
      ..color = AppColors.bronze.withOpacity(0.08)
      ..style = PaintingStyle.fill;
    for (double x = pad + 20; x < w - pad; x += 36) {
      for (double y = pad + 20; y < h - pad; y += 36) {
        canvas.drawCircle(Offset(x, y), 1.5, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ViewfinderPainter old) =>
      old.scanProgress != scanProgress || old.pulseProgress != pulseProgress;
}

// ── Tip Chip ──────────────────────────────────────────────────────────────────
class _TipChip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _TipChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Column(
          children: [
            Icon(icon, size: 16, color: AppColors.bronze),
            const SizedBox(height: 4),
            Text(
              text,
              style: AppTextStyles.bodySm.copyWith(
                fontSize: 10,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
