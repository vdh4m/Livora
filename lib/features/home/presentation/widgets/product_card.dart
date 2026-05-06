import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/product.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;         // Opens product detail sheet
  final VoidCallback? onAddToCart;   // Adds to cart + navigates to cart
  final VoidCallback? onWishlist;    // Toggles wishlist
  final VoidCallback? onViewAR;
  final bool isWishlisted;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onAddToCart,
    this.onWishlist,
    this.onViewAR,
    this.isWishlisted = false,
  });

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final cardW = (screenW * 0.45).clamp(160.0, 240.0);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: cardW,
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.surfaceBorder, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image area ─────────────────────────────────────────────
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    child: _ProductImage(
                      imageUrl: product.imageUrl,
                      category: product.category,
                      seed: product.id.hashCode,
                    ),
                  ),
                  // Store badge
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: _StoreBadge(store: product.store),
                    ),
                  ),
                // Wishlist button
                Positioned(
                  top: 6,
                  right: 6,
                  child: GestureDetector(
                    onTap: onWishlist,
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: isWishlisted
                            ? AppColors.error.withOpacity(0.15)
                            : AppColors.ink.withOpacity(0.7),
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
              ],
            ),
          ),

            // ── Info ───────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category label
                  Text(
                    product.category.toUpperCase(),
                    style: AppTextStyles.labelSm.copyWith(
                      color: AppColors.bronze,
                      fontSize: 9,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Name
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelLg.copyWith(fontSize: 13),
                  ),
                  const SizedBox(height: 6),

                  // Rating row
                  if (product.rating != null)
                    Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            size: 13, color: AppColors.bronze),
                        const SizedBox(width: 3),
                        Text(
                          product.rating!.toStringAsFixed(1),
                          style: AppTextStyles.bodySm.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '(${product.reviewCount ?? 0})',
                          style: AppTextStyles.bodySm.copyWith(
                            color: AppColors.textHint,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),

                  const SizedBox(height: 10),

                  // Price + Cart button row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          product.formattedPrice,
                          style: AppTextStyles.labelLg.copyWith(
                            color: AppColors.bronzeLight,
                            fontSize: 13,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      // Cart button — adds to cart and goes to cart page
                      GestureDetector(
                        onTap: onAddToCart,
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 5),
                          decoration: BoxDecoration(
                            // ignore: deprecated_member_use
                            color: AppColors.bronze.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.bronze.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: const Icon(
                            Icons.shopping_bag_outlined,
                            size: 14,
                            color: AppColors.bronze,
                          ),
                        ),
                      ),
                    ],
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

// ── Product Image — shows real URL or illustrated fallback ───────────────────
class _ProductImage extends StatelessWidget {
  final String imageUrl;
  final String category;
  final int seed;

  const _ProductImage({
    required this.imageUrl,
    required this.category,
    required this.seed,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isNotEmpty && imageUrl.startsWith('http')) {
      return Image.network(
        imageUrl,
        fit: BoxFit.contain,
        color: Colors.white,
        colorBlendMode: BlendMode.modulate,
        errorBuilder: (_, __, ___) => _Illustration(
          category: category,
          seed: seed,
        ),
        loadingBuilder: (_, child, progress) {
          if (progress == null) return child;
          return Container(
            color: AppColors.inkMid,
            child: Center(
              child: CircularProgressIndicator(
                value: progress.expectedTotalBytes != null
                    ? progress.cumulativeBytesLoaded /
                        progress.expectedTotalBytes!
                    : null,
                strokeWidth: 2,
                color: AppColors.bronze,
              ),
            ),
          );
        },
      );
    }
    return _Illustration(category: category, seed: seed);
  }
}

class _Illustration extends StatelessWidget {
  final String category;
  final int seed;
  const _Illustration({required this.category, required this.seed});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.inkMid,
      child: CustomPaint(
        painter: _ProductIllustrationPainter(
          category: category,
          seed: seed,
        ),
      ),
    );
  }
}

// ── Store badge ───────────────────────────────────────────────────────────────
class _StoreBadge extends StatelessWidget {
  final String store;
  const _StoreBadge({required this.store});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.ink.withOpacity(0.80),
        borderRadius: BorderRadius.circular(6),
        border:
            Border.all(color: AppColors.surfaceBorder.withOpacity(0.6), width: 1),
      ),
      child: Text(
        store,
        style: AppTextStyles.labelSm.copyWith(
          color: AppColors.cream,
          fontSize: 9,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

// ── Illustration painter per category ─────────────────────────────────────────
class _ProductIllustrationPainter extends CustomPainter {
  final String category;
  final int seed;
  const _ProductIllustrationPainter(
      {required this.category, required this.seed});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final cx = w / 2, cy = h / 2;

    // Warm glow background
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, 0.2),
          radius: 0.8,
          colors: [
            AppColors.bronze.withOpacity(0.06),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    switch (category.toLowerCase()) {
      case 'sofas':
        _drawSofa(canvas, cx, cy, w, h);
      case 'chairs':
        _drawChair(canvas, cx, cy, w, h);
      case 'tables':
        _drawTable(canvas, cx, cy, w, h);
      case 'lighting':
        _drawLamp(canvas, cx, cy, w, h);
      case 'storage':
        _drawShelf(canvas, cx, cy, w, h);
      default:
        _drawGeneric(canvas, cx, cy, w, h);
    }
  }

  void _drawSofa(Canvas canvas, double cx, double cy, double w, double h) {
    final fill = Paint()..color = const Color(0xFF3D2E1E);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .08, cy - 6, w * .84, h * .28),
        const Radius.circular(6),
      ),
      fill,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .08, cy - h * .3, w * .84, h * .26),
        const Radius.circular(6),
      ),
      fill..color = const Color(0xFF332416),
    );
    for (int i = 0; i < 3; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * (.12 + i * .27), cy - h * .28, w * .22, h * .26),
          const Radius.circular(4),
        ),
        fill..color = const Color(0xFF4A3828),
      );
    }
    _legs(canvas, w * .15, cy + h * .22, w * .15, cy + h * .34);
    _legs(canvas, w * .85, cy + h * .22, w * .85, cy + h * .34);
    _shadow(canvas, cx, cy + h * .36, w * .6);
  }

  void _drawChair(Canvas canvas, double cx, double cy, double w, double h) {
    final fill = Paint()..color = const Color(0xFF3D2E1E);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .2, cy - 4, w * .6, h * .22),
        const Radius.circular(5),
      ),
      fill,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .2, cy - h * .32, w * .14, h * .3),
        const Radius.circular(4),
      ),
      fill..color = const Color(0xFF2A1E12),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .66, cy - h * .32, w * .14, h * .3),
        const Radius.circular(4),
      ),
      fill..color = const Color(0xFF2A1E12),
    );
    for (final x in [w * .27, w * .73]) {
      _legs(canvas, x, cy + h * .18, x, cy + h * .34);
    }
    _shadow(canvas, cx, cy + h * .36, w * .44);
  }

  void _drawTable(Canvas canvas, double cx, double cy, double w, double h) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .08, cy - h * .14, w * .84, h * .1),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFF5C3D1E),
    );
    for (final x in [w * .15, w * .85]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - 4, cy - h * .04, 8, h * .32),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFF8B6340),
      );
    }
    _shadow(canvas, cx, cy + h * .3, w * .7);
  }

  void _drawLamp(Canvas canvas, double cx, double cy, double w, double h) {
    canvas.drawCircle(
      Offset(cx, cy - h * .18),
      w * .12,
      Paint()..color = const Color(0xFFFFCC66).withOpacity(0.5),
    );
    final path = Path()
      ..moveTo(cx - w * .22, cy + h * .08)
      ..lineTo(cx + w * .22, cy + h * .08)
      ..lineTo(cx + w * .14, cy - h * .18)
      ..lineTo(cx - w * .14, cy - h * .18)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFF5C3D1E));
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.bronze.withOpacity(0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    canvas.drawLine(
      Offset(cx, cy + h * .08),
      Offset(cx, cy + h * .34),
      Paint()
        ..color = const Color(0xFF8B6340)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy + h * .36), width: w * .4, height: 8),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF8B6340),
    );
    _shadow(canvas, cx, cy + h * .42, w * .4);
  }

  void _drawShelf(Canvas canvas, double cx, double cy, double w, double h) {
    final fill = Paint()..color = const Color(0xFF3D2E1E);
    for (int i = 0; i < 3; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * .1, cy - h * .38 + i * (h * .26), w * .8, h * .06),
          const Radius.circular(3),
        ),
        fill,
      );
    }
    for (final x in [w * .1, w * .9 - 6]) {
      canvas.drawRect(
        Rect.fromLTWH(x, cy - h * .38, 6, h * .78),
        fill..color = const Color(0xFF2A1E12),
      );
    }
    _shadow(canvas, cx, cy + h * .42, w * .72);
  }

  void _drawGeneric(Canvas canvas, double cx, double cy, double w, double h) {
    // Draw a generic furniture piece with shelf-like appearance
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .1, cy - h * .2, w * .8, h * .06),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF5C3D1E),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .1, cy + h * .05, w * .8, h * .06),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF4A3828),
    );
    for (final x in [w * .12, w * .88 - 6]) {
      canvas.drawRect(
        Rect.fromLTWH(x, cy - h * .2, 6, h * .31),
        Paint()..color = const Color(0xFF3D2E1E),
      );
    }
    _shadow(canvas, cx, cy + h * .13, w * .6);
  }

  void _legs(Canvas canvas, double x1, double y1, double x2, double y2) {
    canvas.drawLine(
      Offset(x1, y1),
      Offset(x2, y2),
      Paint()
        ..color = const Color(0xFF8B6340)
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
  }

  void _shadow(Canvas canvas, double cx, double y, double width) {
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(cx, y), width: width, height: 8),
      Paint()..color = Colors.black.withOpacity(0.25),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}
