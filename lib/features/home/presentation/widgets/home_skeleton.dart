import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class HomeSkeleton extends StatefulWidget {
  const HomeSkeleton({super.key});

  @override
  State<HomeSkeleton> createState() => _HomeSkeletonState();
}

class _HomeSkeletonState extends State<HomeSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _shimmer;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
    _shimmer = Tween<double>(begin: -1.5, end: 1.5).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmer,
      builder: (_, __) => SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header skeleton
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _bone(width: 140, height: 14),
                  const SizedBox(height: 8),
                  _bone(width: 220, height: 28),
                  const SizedBox(height: 6),
                  _bone(width: 180, height: 14),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Category chips
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: 5,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => _bone(
                  width: 60 + (i * 8).toDouble(),
                  height: 38,
                  radius: 20,
                ),
              ),
            ),

            const SizedBox(height: 28),

            // Section header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: _bone(width: 160, height: 18),
            ),
            const SizedBox(height: 16),

            // Room cards
            SizedBox(
              height: 180,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: 3,
                separatorBuilder: (_, __) => const SizedBox(width: 16),
                itemBuilder: (_, __) => _bone(width: 260, height: 180, radius: 20),
              ),
            ),

            const SizedBox(height: 28),

            // Section header 2
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: _bone(width: 140, height: 18),
            ),
            const SizedBox(height: 16),

            // Product cards
            SizedBox(
              height: 280,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: 4,
                separatorBuilder: (_, __) => const SizedBox(width: 16),
                itemBuilder: (_, __) => _bone(width: 200, height: 280, radius: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bone({
    required double width,
    required double height,
    double radius = 8,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment(_shimmer.value - 1, 0),
          end: Alignment(_shimmer.value, 0),
          colors: [
            AppColors.surfaceElevated,
            AppColors.surfaceBorder.withOpacity(0.6),
            AppColors.surfaceElevated,
          ],
        ),
      ),
    );
  }
}
