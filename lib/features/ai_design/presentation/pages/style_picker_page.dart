import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/design_concept.dart';
import '../bloc/design_generator_bloc.dart';
import '../bloc/design_generator_event.dart';
import '../bloc/design_generator_state.dart';
// ignore: unused_import
import 'design_results_page.dart';
import 'design_loading_page.dart';

class StylePickerPage extends StatelessWidget {
  const StylePickerPage({super.key});

  static const _styles = [
    DesignStyle.modern,
    DesignStyle.scandinavian,
    DesignStyle.bohemian,
    DesignStyle.classic,
    DesignStyle.industrial,
  ];

  static const _styleColors = {
    DesignStyle.modern:       [Color(0xFF2C2C2C), Color(0xFFF5F5F5)],
    DesignStyle.scandinavian: [Color(0xFFDDD5C8), Color(0xFF8B7355)],
    DesignStyle.bohemian:     [Color(0xFF8B4513), Color(0xFFD4A060)],
    DesignStyle.classic:      [Color(0xFF1C2840), Color(0xFFC49A5A)],
    DesignStyle.industrial:   [Color(0xFF3D3D3D), Color(0xFF8B6340)],
  };

  @override
  Widget build(BuildContext context) {
    return BlocListener<DesignGeneratorBloc, DesignGeneratorState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == DesignGeneratorStatus.generating) {
          Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => BlocProvider.value(
              value: context.read<DesignGeneratorBloc>(),
              child: const DesignLoadingPage(),
            ),
          ));
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.ink,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ───────────────────────────────────────────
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
                        Text('Your Preferences',
                            style: AppTextStyles.displayMd
                                .copyWith(fontSize: 18)),
                        Text('Help AI understand your taste',
                            style: AppTextStyles.bodyMd
                                .copyWith(fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                  child: BlocBuilder<DesignGeneratorBloc,
                      DesignGeneratorState>(
                    builder: (context, state) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Room preview ──────────────────────────
                          if (state.capturedImagePath != null)
                            _RoomPreview(
                              imagePath: state.capturedImagePath!),

                          const SizedBox(height: 24),

                          // ── Style section ─────────────────────────
                          Text('Choose a style',
                              style: AppTextStyles.labelSm.copyWith(
                                letterSpacing: 1.5)),
                          const SizedBox(height: 12),

                          // 2-column style grid
                          GridView.count(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 2.2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            children: _styles.map((s) {
                              final isSelected = state.selectedStyle == s;
                              final colors = _styleColors[s]!;
                              return _StyleCard(
                                style: s,
                                isSelected: isSelected,
                                gradientColors: colors,
                                onTap: () => context
                                    .read<DesignGeneratorBloc>()
                                    .add(StyleSelected(s)),
                              );
                            }).toList(),
                          ),

                          const SizedBox(height: 28),

                          // ── Budget section ────────────────────────
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Max Budget',
                                  style: AppTextStyles.labelSm.copyWith(
                                      letterSpacing: 1.5)),
                              Text(
                                _fmt(state.maxBudget),
                                style: AppTextStyles.labelLg.copyWith(
                                    color: AppColors.bronzeLight),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: AppColors.bronze,
                              inactiveTrackColor: AppColors.surfaceBorder,
                              thumbColor: AppColors.bronzeLight,
                              overlayColor:
                                  AppColors.bronze.withOpacity(0.12),
                              trackHeight: 4,
                              thumbShape: const RoundSliderThumbShape(
                                  enabledThumbRadius: 10),
                            ),
                            child: Slider(
                              value: state.maxBudget,
                              min: 5000,
                              max: 200000,
                              divisions: 195,
                              onChanged: (v) => context
                                  .read<DesignGeneratorBloc>()
                                  .add(BudgetChanged(v)),
                            ),
                          ),

                          // Budget quick chips
                          Row(
                            children: [5000, 25000, 50000, 100000]
                                .map((v) => Padding(
                                      padding: const EdgeInsets.only(
                                          right: 8),
                                      child: _BudgetChip(
                                        label: _fmt(v.toDouble()),
                                        isSelected:
                                            state.maxBudget == v,
                                        onTap: () => context
                                            .read<DesignGeneratorBloc>()
                                            .add(BudgetChanged(
                                                v.toDouble())),
                                      ),
                                    ))
                                .toList(),
                          ),

                          const SizedBox(height: 32),
                        ],
                      );
                    },
                  ),
                ),
              ),

              // ── Generate button ───────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: BlocBuilder<DesignGeneratorBloc,
                    DesignGeneratorState>(
                  builder: (context, state) {
                    return GestureDetector(
                      onTap: () => context
                          .read<DesignGeneratorBloc>()
                          .add(const GenerateDesignRequested()),
                      child: Container(
                        height: 56,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              AppColors.bronzeDark,
                              AppColors.bronze,
                              AppColors.bronzeLight,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.bronze.withOpacity(0.35),
                              blurRadius: 20,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.auto_awesome_rounded,
                                  color: AppColors.ink, size: 20),
                              const SizedBox(width: 10),
                              Text(
                                'Generate My Designs',
                                style: AppTextStyles.button.copyWith(
                                    letterSpacing: 0.8),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _fmt(double v) {
    final f = v.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return '$f EGP';
  }
}

// ── Room Preview ──────────────────────────────────────────────────────────────
class _RoomPreview extends StatelessWidget {
  final String imagePath;
  const _RoomPreview({required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        children: [
          Image.file(
            File(imagePath),
            height: 160,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
          Positioned(
            bottom: 10, left: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.ink.withOpacity(0.75),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle_outline_rounded,
                      size: 14, color: AppColors.success),
                  const SizedBox(width: 5),
                  Text('Room captured',
                      style: AppTextStyles.bodySm.copyWith(
                          color: AppColors.textPrimary, fontSize: 11)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Style Card ────────────────────────────────────────────────────────────────
class _StyleCard extends StatelessWidget {
  final DesignStyle style;
  final bool isSelected;
  final List<Color> gradientColors;
  final VoidCallback onTap;

  const _StyleCard({
    required this.style,
    required this.isSelected,
    required this.gradientColors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isSelected
                ? gradientColors
                : [AppColors.surfaceElevated, AppColors.inkMid],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.bronzeLight : AppColors.surfaceBorder,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: gradientColors[1].withOpacity(0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ]
              : [],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Text(style.emoji,
                  style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  style.label,
                  style: AppTextStyles.labelLg.copyWith(
                    color: isSelected
                        ? Colors.white
                        : AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ),
              if (isSelected)
                const Icon(Icons.check_circle_rounded,
                    size: 16, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Budget Chip ───────────────────────────────────────────────────────────────
class _BudgetChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  const _BudgetChip(
      {required this.label,
      required this.isSelected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.bronze.withOpacity(0.15)
              : AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.bronze : AppColors.surfaceBorder,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.bodySm.copyWith(
            color: isSelected ? AppColors.bronzeLight : AppColors.textSecondary,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}
