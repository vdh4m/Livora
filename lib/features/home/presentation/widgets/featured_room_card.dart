import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/room_design.dart';

class FeaturedRoomCard extends StatelessWidget {
  final RoomDesign room;
  final VoidCallback? onTap;
  final VoidCallback? onWishlist;
  final VoidCallback? onAddToCart;
  final bool isWishlisted;

  const FeaturedRoomCard({
    super.key,
    required this.room,
    this.onTap,
    this.onWishlist,
    this.onAddToCart,
    this.isWishlisted = false,
  });

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final cardW = (screenW * 0.62).clamp(200.0, 280.0);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: cardW,
        decoration: BoxDecoration(
          color: AppColors.inkMid,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.surfaceBorder, width: 1),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Room illustration
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: CustomPaint(
                painter: _RoomIllustrationPainter(style: room.style),
              ),
            ),

            // Bottom gradient
            Positioned(
              bottom: 0, left: 0, right: 0,
              child: Container(
                height: 100,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(20),
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      AppColors.ink.withOpacity(0.92),
                    ],
                  ),
                ),
              ),
            ),

            // Style chip (top-left)
            Positioned(
              top: 12, left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.bronze.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  room.style.toUpperCase(),
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.ink,
                    fontSize: 9,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ),

            // Heart (wishlist) button top-right
            Positioned(
              top: 8, right: 8,
              child: GestureDetector(
                onTap: onWishlist,
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: isWishlisted
                        ? AppColors.error.withOpacity(0.15)
                        : AppColors.ink.withOpacity(0.65),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isWishlisted
                        ? Icons.favorite_rounded
                        : Icons.favorite_outline_rounded,
                    size: 16,
                    color: isWishlisted
                        ? AppColors.error
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),

            // Info (bottom)
            Positioned(
              bottom: 14, left: 16, right: 16,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          room.title,
                          style: AppTextStyles.labelLg.copyWith(fontSize: 15),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${room.productIds.length} pieces · ${room.formattedPrice}',
                          style: AppTextStyles.bodySm.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Cart button
                  GestureDetector(
                    onTap: onAddToCart,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 34,
                      height: 34,
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: AppColors.surfaceBorder, width: 1),
                      ),
                      child: const Icon(
                        Icons.shopping_bag_outlined,
                        size: 15,
                        color: AppColors.bronze,
                      ),
                    ),
                  ),

                  // Arrow / view button
                  GestureDetector(
                    onTap: onTap,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: AppColors.bronze,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        size: 16,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Room Illustration Painter ─────────────────────────────────────────────────
class _RoomIllustrationPainter extends CustomPainter {
  final String style;
  const _RoomIllustrationPainter({required this.style});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final cx = w / 2;

    final bgColor = switch (style) {
      'Modern'       => const Color(0xFF1A1612),
      'Scandinavian' => const Color(0xFF16181A),
      'Bohemian'     => const Color(0xFF1A1410),
      _              => const Color(0xFF171410),
    };
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = bgColor);

    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, 0.4),
          radius: 0.9,
          colors: [
            AppColors.bronze.withOpacity(0.09),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    canvas.drawRect(
      Rect.fromLTWH(0, h * .65, w, h * .35),
      Paint()..color = AppColors.surface,
    );

    canvas.drawLine(
      Offset(0, h * .65),
      Offset(w, h * .65),
      Paint()
        ..color = AppColors.surfaceBorder.withOpacity(0.5)
        ..strokeWidth = 1,
    );

    final gridP = Paint()
      ..color = AppColors.surfaceBorder.withOpacity(0.25)
      ..strokeWidth = 0.6;
    for (double x = 0; x < w; x += 40) {
      canvas.drawLine(Offset(x, h * .65), Offset(x, h), gridP);
    }

    _drawSofa(canvas, cx, h * .56, w);
    _drawLamp(canvas, w * .82, h * .48, w);
    _drawSideTable(canvas, cx - w * .34, h * .60);
  }

  void _drawSofa(Canvas canvas, double cx, double cy, double w) {
    final fill = Paint();
    fill.color = const Color(0xFF3D2E1E);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: w * .64, height: 28),
        const Radius.circular(5),
      ),
      fill,
    );
    fill.color = const Color(0xFF2A1E12);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy - 22), width: w * .64, height: 22),
        const Radius.circular(5),
      ),
      fill,
    );
    for (int i = 0; i < 3; i++) {
      fill.color = const Color(0xFF4A3828);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - w * .30 + i * (w * .21), cy - 20, w * .19, 20),
          const Radius.circular(3),
        ),
        fill,
      );
    }
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy + 18), width: w * .52, height: 8),
      Paint()..color = Colors.black.withOpacity(0.3),
    );
  }

  void _drawLamp(Canvas canvas, double x, double y, double w) {
    canvas.drawCircle(
      Offset(x, y - 10),
      12,
      Paint()..color = const Color(0xFFFFCC66).withOpacity(0.4),
    );
    final shade = Path()
      ..moveTo(x - 14, y + 10)
      ..lineTo(x + 14, y + 10)
      ..lineTo(x + 8, y - 8)
      ..lineTo(x - 8, y - 8)
      ..close();
    canvas.drawPath(shade, Paint()..color = const Color(0xFF5C3D1E));
    canvas.drawLine(
      Offset(x, y + 10),
      Offset(x, y + 32),
      Paint()
        ..color = const Color(0xFF8B6340)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawSideTable(Canvas canvas, double x, double y) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x, y - 8), width: 36, height: 6),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF5C3D1E),
    );
    for (final lx in [x - 12.0, x + 12.0]) {
      canvas.drawLine(
        Offset(lx, y - 5),
        Offset(lx, y + 10),
        Paint()
          ..color = const Color(0xFF8B6340)
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}
