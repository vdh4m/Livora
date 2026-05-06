import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class LivoraBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final int cartBadgeCount;

  const LivoraBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.cartBadgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(
          top: BorderSide(color: AppColors.surfaceBorder, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              _NavBtn(
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: 'Home',
                isSelected: currentIndex == 0,
                onTap: () => onTap(0),
              ),
              _NavBtn(
                icon: Icons.explore_outlined,
                activeIcon: Icons.explore_rounded,
                label: 'Explore',
                isSelected: currentIndex == 1,
                onTap: () => onTap(1),
              ),
              // AR tab — elevated pill
              Expanded(
                child: GestureDetector(
                  onTap: () => onTap(2),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 52, height: 52,
                        margin: const EdgeInsets.only(bottom: 2),
                        decoration: BoxDecoration(
                          color: currentIndex == 2
                              ? AppColors.bronze
                              : AppColors.inkMid,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: currentIndex == 2
                                ? AppColors.bronzeLight
                                : AppColors.surfaceBorder,
                          ),
                          boxShadow: currentIndex == 2
                              ? [
                                  BoxShadow(
                                    color: AppColors.bronze.withOpacity(0.35),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  )
                                ]
                              : [],
                        ),
                        child: Icon(
                          Icons.view_in_ar_rounded,
                          size: 24,
                          color: currentIndex == 2
                              ? AppColors.ink
                              : AppColors.textSecondary,
                        ),
                      ),
                      Text('AR',
                          style: AppTextStyles.labelSm.copyWith(
                            color: currentIndex == 2
                                ? AppColors.bronzeLight
                                : AppColors.textHint,
                            fontSize: 10,
                          )),
                    ],
                  ),
                ),
              ),
              // Cart tab with badge
              Expanded(
                child: GestureDetector(
                  onTap: () => onTap(3),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 40, height: 32,
                            decoration: BoxDecoration(
                              color: currentIndex == 3
                                  ? AppColors.bronze.withOpacity(0.12)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              currentIndex == 3
                                  ? Icons.shopping_bag_rounded
                                  : Icons.shopping_bag_outlined,
                              size: 22,
                              color: currentIndex == 3
                                  ? AppColors.bronzeLight
                                  : AppColors.textSecondary,
                            ),
                          ),
                          // Badge
                          if (cartBadgeCount > 0)
                            Positioned(
                              top: -4,
                              right: -4,
                              child: Container(
                                width: 16,
                                height: 16,
                                decoration: const BoxDecoration(
                                  color: AppColors.bronze,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    cartBadgeCount > 9
                                        ? '9+'
                                        : '$cartBadgeCount',
                                    style: const TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text('Cart',
                          style: AppTextStyles.labelSm.copyWith(
                            color: currentIndex == 3
                                ? AppColors.bronzeLight
                                : AppColors.textHint,
                            fontSize: 10,
                          )),
                    ],
                  ),
                ),
              ),
              _NavBtn(
                icon: Icons.person_outline_rounded,
                activeIcon: Icons.person_rounded,
                label: 'Profile',
                isSelected: currentIndex == 4,
                onTap: () => onTap(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavBtn extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavBtn({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: isSelected ? 44 : 40,
                height: isSelected ? 36 : 32,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.bronze.withOpacity(0.12)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isSelected ? activeIcon : icon,
                  size: 22,
                  color: isSelected
                      ? AppColors.bronzeLight
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 3),
              Text(label,
                  style: AppTextStyles.labelSm.copyWith(
                    color: isSelected
                        ? AppColors.bronzeLight
                        : AppColors.textHint,
                    fontSize: 10,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}
