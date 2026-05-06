import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class PageIndicatorDots extends StatelessWidget {
  final int count;
  final int current;

  const PageIndicatorDots({
    super.key,
    required this.count,
    required this.current,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (i) {
        final isActive = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 24 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.bronze
                : AppColors.surfaceBorder,
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}
