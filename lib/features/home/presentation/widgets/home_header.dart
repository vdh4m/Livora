import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class HomeHeader extends StatelessWidget {
  final String? userName;
  final VoidCallback? onScanTap;
  final VoidCallback? onNotificationTap;

  const HomeHeader({
    super.key,
    this.userName,
    this.onScanTap,
    this.onNotificationTap,
  });

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final hPad = MediaQuery.of(context).size.width < 360 ? 16.0 : 24.0;
    return Padding(
      padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: greeting + notification
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _greeting,
                      style: AppTextStyles.bodySm.copyWith(
                        color: AppColors.textSecondary,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      userName != null
                          ? 'Welcome back, ${userName!.split(' ').first}.'
                          : 'Design your space.',
                      style: AppTextStyles.displayMd.copyWith(fontSize: 24),
                    ),
                  ],
                ),
              ),
              // Notification button
              GestureDetector(
                onTap: onNotificationTap,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                        color: AppColors.surfaceBorder, width: 1),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(
                        Icons.notifications_outlined,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                      // Unread dot
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AppColors.bronze,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Scan CTA card
          GestureDetector(
            onTap: onScanTap,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.bronze.withOpacity(0.18),
                    AppColors.surfaceElevated,
                  ],
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.bronze.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  // Icon box
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.bronze.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.document_scanner_outlined,
                      color: AppColors.bronze,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Scan Your Room',
                          style: AppTextStyles.labelLg.copyWith(fontSize: 14),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Point camera · AI designs your space',
                          style: AppTextStyles.bodySm.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: AppColors.bronze,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
