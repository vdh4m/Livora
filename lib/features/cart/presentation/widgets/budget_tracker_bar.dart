import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class BudgetTrackerBar extends StatelessWidget {
  final double fraction;       // 0.0 – 1.0
  final String spent;
  final String budget;
  final bool isOverBudget;

  const BudgetTrackerBar({
    super.key,
    required this.fraction,
    required this.spent,
    required this.budget,
    required this.isOverBudget,
  });

  @override
  Widget build(BuildContext context) {
    final barColor = isOverBudget ? AppColors.error : AppColors.bronze;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isOverBudget
              ? AppColors.error.withOpacity(0.4)
              : AppColors.surfaceBorder,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isOverBudget ? '⚠ Over Budget' : 'Budget Tracker',
                style: AppTextStyles.labelLg.copyWith(
                  fontSize: 13,
                  color: isOverBudget ? AppColors.error : AppColors.textPrimary,
                ),
              ),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: spent,
                      style: AppTextStyles.labelLg.copyWith(
                        color: barColor,
                        fontSize: 13,
                      ),
                    ),
                    TextSpan(
                      text: ' / $budget',
                      style: AppTextStyles.bodySm.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Stack(
              children: [
                // Background track
                Container(
                  height: 6,
                  color: AppColors.surfaceBorder,
                ),
                // Filled portion
                AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  widthFactor: fraction.clamp(0.0, 1.0),
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: barColor,
                      gradient: isOverBudget
                          ? null
                          : const LinearGradient(colors: [
                              AppColors.bronzeDark,
                              AppColors.bronzeLight,
                            ]),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isOverBudget) ...[
            const SizedBox(height: 8),
            Text(
              'Remove some items to stay within budget.',
              style: AppTextStyles.bodySm.copyWith(
                color: AppColors.error,
                fontSize: 11,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
