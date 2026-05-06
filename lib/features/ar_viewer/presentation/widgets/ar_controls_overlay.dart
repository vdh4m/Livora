import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../bloc/ar_bloc.dart';
import '../bloc/ar_event.dart';
import '../bloc/ar_state.dart';
import '../../../pro/presentation/bloc/pro_bloc.dart';
import '../../../pro/presentation/bloc/pro_event.dart';
import '../../../pro/presentation/bloc/pro_state.dart';
import '../../../pro/domain/entities/client_project.dart';
import '../../../../injection/injection_container.dart';
import '../../../../core/services/supabase_storage_service.dart';
import 'package:firebase_auth/firebase_auth.dart' hide User;
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class ARControlsOverlay extends StatelessWidget {
  const ARControlsOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ARBloc, ARState>(
      builder: (context, state) {
        final bloc = context.read<ARBloc>();
        final isPlaced = state.isPlaced ||
            state.status == ARStatus.screenshotTaken;

        return Column(
          children: [
            // ── Top bar ────────────────────────────────────────────
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    // Back
                    _CircleButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 12),
                    // Furniture name
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.ink.withOpacity(0.65),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Text(
                          state.furniture?.name ?? 'AR Viewer',
                          style: AppTextStyles.labelLg
                              .copyWith(fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Reset
                    _CircleButton(
                      icon: Icons.refresh_rounded,
                      onTap: () =>
                          bloc.add(const ARSessionReset()),
                    ),
                  ],
                ),
              ),
            ),

            const Spacer(),

            // ── Status hint ────────────────────────────────────────
            if (state.status == ARStatus.scanning)
              const _ScanHint(message: 'Move camera slowly to detect surfaces'),
            if (state.status == ARStatus.surfaceFound && !isPlaced)
              const _ScanHint(
                message: 'Surface found! Tap anywhere to place',
                color: AppColors.success,
              ),
            if (state.status == ARStatus.screenshotTaken)
              const _ScanHint(
                message: '📸 Screenshot saved!',
                color: AppColors.bronzeLight,
              ),

            const SizedBox(height: 12),

            // ── Bottom control panel (visible only when placed) ────
            if (isPlaced) _ControlPanel(state: state),

            const SizedBox(height: 16),
          ],
        );
      },
    );
  }
}

// ── Scan hint banner ──────────────────────────────────────────────────────────
class _ScanHint extends StatelessWidget {
  final String message;
  final Color? color;
  const _ScanHint({required this.message, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.ink.withOpacity(0.72),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: (color ?? AppColors.textSecondary).withOpacity(0.4),
        ),
      ),
      child: Text(
        message,
        style: AppTextStyles.bodySm.copyWith(
          color: color ?? AppColors.textPrimary,
          fontSize: 12,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

// ── Control panel ─────────────────────────────────────────────────────────────
class _ControlPanel extends StatefulWidget {
  final ARState state;
  const _ControlPanel({required this.state});

  @override
  State<_ControlPanel> createState() => _ControlPanelState();
}

class _ControlPanelState extends State<_ControlPanel> {
  bool _showColors = false;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ARBloc>();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.ink.withOpacity(0.82),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Color picker (expandable) ─────────────────────────
          AnimatedSize(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            child: _showColors
                ? _ColorPicker(
                    current: widget.state.furniture!.color,
                    category:
                        widget.state.furniture?.category ?? 'default',
                    onPick: (c) {
                      bloc.add(ARFurnitureRecolored(c));
                      setState(() => _showColors = false);
                    },
                  )
                : const SizedBox.shrink(),
          ),

          if (_showColors) const SizedBox(height: 12),

          // ── Main controls row ─────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // Rotate left
              _LabeledButton(
                icon: Icons.rotate_left_rounded,
                label: 'Left',
                onTap: () => bloc.add(
                    const ARFurnitureRotated(-15)),
              ),
              // Rotate right
              _LabeledButton(
                icon: Icons.rotate_right_rounded,
                label: 'Right',
                onTap: () => bloc.add(
                    const ARFurnitureRotated(15)),
              ),
              // Scale down
              _LabeledButton(
                icon: Icons.remove_rounded,
                label: 'Smaller',
                onTap: () => bloc.add(
                    const ARFurnitureScaled(0.9)),
              ),
              // Scale up
              _LabeledButton(
                icon: Icons.add_rounded,
                label: 'Larger',
                onTap: () => bloc.add(
                    const ARFurnitureScaled(1.1)),
              ),
              // Recolor
              _LabeledButton(
                icon: Icons.palette_outlined,
                label: 'Color',
                isActive: _showColors,
                activeColor: widget.state.furniture!.color,
                onTap: () =>
                    setState(() => _showColors = !_showColors),
              ),
              // Screenshot
              _LabeledButton(
                icon: Icons.camera_alt_outlined,
                label: 'Photo',
                onTap: () =>
                    bloc.add(const ARScreenshotRequested()),
              ),
              // Save to Workspace
              BlocBuilder<ProBloc, ProState>(
                builder: (context, proState) {
                  if (proState.projects.isEmpty) return const SizedBox.shrink();
                  return _LabeledButton(
                    icon: Icons.folder_special_outlined,
                    label: 'Save',
                    onTap: () => _showWorkspaceSelector(context, proState.projects),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showWorkspaceSelector(BuildContext context, List<ClientProject> projects) {
    // Capture references before modal opens
    final proBloc = context.read<ProBloc>();
    final scaffoldMsg = ScaffoldMessenger.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (modalCtx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              Text('Save Design to Workspace',
                  style: AppTextStyles.displayMd.copyWith(fontSize: 18)),
              const SizedBox(height: 16),
              ...projects.map((p) {
                return ListTile(
                  leading: const Icon(Icons.folder_rounded, color: AppColors.bronze),
                  title: Text(p.clientName, style: AppTextStyles.labelMd),
                  subtitle: Text(p.roomStyle, style: AppTextStyles.bodySm),
                  trailing: const Icon(Icons.add_circle_outline_rounded, color: AppColors.textSecondary),
                  onTap: () {
                    Navigator.pop(modalCtx);
                    _captureAndSave(context, p, proBloc, scaffoldMsg);
                  },
                );
              }),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Future<void> _captureAndSave(
    BuildContext context,
    ClientProject project,
    ProBloc proBloc,
    ScaffoldMessengerState scaffoldMsg,
  ) async {
    final arBloc = context.read<ARBloc>();

    scaffoldMsg.showSnackBar(
      const SnackBar(content: Text('Capturing and uploading design...')),
    );

    try {
      // 1. Capture screen
      final imageBytes = await arBloc.screenshotController.capture(pixelRatio: 2.0);
      if (imageBytes == null) throw Exception('Failed to capture screen');

      // 2. Save locally
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/design_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(imageBytes);

      // 3. Upload to Supabase
      final userId = FirebaseAuth.instance.currentUser?.uid ?? 'unknown';
      final storage = sl<SupabaseStorageService>();
      final url = await storage.uploadProjectDesign(
        userId: userId,
        projectId: project.id,
        imageFile: file,
      );

      // 4. Update project — use List<String>.from() to avoid type error
      final updated = project.copyWith(
        savedDesignConcepts: List<String>.from(project.savedDesignConcepts)..add(url),
      );
      proBloc.add(ProProjectUpdated(updated));

      scaffoldMsg.showSnackBar(
        SnackBar(
          content: Text('✅ Design saved to ${project.clientName}!'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      scaffoldMsg.showSnackBar(
        SnackBar(
          content: Text('Failed to save design: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
}

// ── Color picker strip ────────────────────────────────────────────────────────
class _ColorPicker extends StatelessWidget {
  final Color current;
  final String category;
  final ValueChanged<Color> onPick;

  const _ColorPicker({
    required this.current,
    required this.category,
    required this.onPick,
  });

  static const _colors = [
    Color(0xFF4A3828), Color(0xFF2C2C2C), Color(0xFFF5F5F0),
    Color(0xFF1C3A4A), Color(0xFF8B4513), Color(0xFFD4C5A9),
    Color(0xFF5C3D5E), Color(0xFFC49A5A), Color(0xFF3D5C3D),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Choose colour',
            style: AppTextStyles.labelSm
                .copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: _colors.map((c) {
            // ignore: deprecated_member_use
            final isSelected = current.value == c.value;
            return GestureDetector(
              onTap: () => onPick(c),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: isSelected ? 34 : 28,
                height: isSelected ? 34 : 28,
                decoration: BoxDecoration(
                  color: c,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? AppColors.bronzeLight
                        : AppColors.surfaceBorder,
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: c.withOpacity(0.4),
                            blurRadius: 8,
                          )
                        ]
                      : null,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ── Labelled icon button ──────────────────────────────────────────────────────
class _LabeledButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isActive;
  final Color? activeColor;

  const _LabeledButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
    this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isActive
                  ? (activeColor ?? AppColors.bronze)
                  : AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: isActive
                    ? (activeColor ?? AppColors.bronze)
                    : AppColors.surfaceBorder,
              ),
            ),
            child: Icon(icon,
                size: 20,
                color: isActive ? Colors.white : AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(label,
              style:
                  AppTextStyles.bodySm.copyWith(fontSize: 9)),
        ],
      ),
    );
  }
}

// ── Circle icon button ────────────────────────────────────────────────────────
class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.ink.withOpacity(0.65),
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Icon(icon, size: 17, color: AppColors.textSecondary),
      ),
    );
  }
}
