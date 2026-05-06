import 'dart:io';
import 'package:flutter/material.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../cart/presentation/bloc/cart_event.dart';
import '../../../cart/domain/entities/cart_item.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/design_concept.dart';
import '../../domain/entities/design_product.dart';
import '../bloc/design_generator_bloc.dart';
import '../bloc/design_generator_event.dart';
import '../bloc/design_generator_state.dart';

class DesignResultsPage extends StatefulWidget {
  const DesignResultsPage({super.key});

  @override
  State<DesignResultsPage> createState() => _DesignResultsPageState();
}

class _DesignResultsPageState extends State<DesignResultsPage> {
  final _pageCtrl = PageController(viewportFraction: 0.9);
  int _currentPage = 0;

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DesignGeneratorBloc, DesignGeneratorState>(
      builder: (context, state) {
        final concepts = state.concepts;

        return Scaffold(
          backgroundColor: AppColors.ink,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header ─────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          context.read<DesignGeneratorBloc>()
                              .add(const DesignGeneratorReset());
                          Navigator.of(context)
                              .popUntil((r) => r.isFirst);
                        },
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
                          Text('Your Designs',
                              style: AppTextStyles.displayMd
                                  .copyWith(fontSize: 18)),
                          Text(
                            '${concepts.length} concepts · swipe to explore',
                            style: AppTextStyles.bodyMd
                                .copyWith(fontSize: 12),
                          ),
                        ],
                      ),
                      const Spacer(),
                      // Try again
                      GestureDetector(
                        onTap: () {
                          context.read<DesignGeneratorBloc>()
                              .add(const DesignGeneratorReset());
                          Navigator.of(context).pop();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(10),
                            border:
                                Border.all(color: AppColors.surfaceBorder),
                          ),
                          child: Text('Regenerate',
                              style: AppTextStyles.bodySm.copyWith(
                                  color: AppColors.bronze, fontSize: 11)),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ── Page indicators ────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: List.generate(concepts.length, (i) {
                      final isActive = i == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.only(right: 6),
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
                  ),
                ),

                const SizedBox(height: 14),

                // ── Swipeable concept cards ────────────────────────
                Expanded(
                  child: PageView.builder(
                    controller: _pageCtrl,
                    onPageChanged: (i) =>
                        setState(() => _currentPage = i),
                    itemCount: concepts.length,
                    itemBuilder: (_, i) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: _ConceptCard(
                        concept: concepts[i],
                        imagePath: state.capturedImagePath,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Concept Card ──────────────────────────────────────────────────────────────
class _ConceptCard extends StatefulWidget {
  final DesignConcept concept;
  final String? imagePath;

  const _ConceptCard({required this.concept, this.imagePath});

  @override
  State<_ConceptCard> createState() => _ConceptCardState();
}

class _ConceptCardState extends State<_ConceptCard> {
  DesignProduct? _selectedProduct;

  @override
  Widget build(BuildContext context) {
    final concept = widget.concept;
    // ignore: unused_local_variable
    final mq = MediaQuery.of(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Room image with product hotspots ──────────────────
          Expanded(
            flex: 5,
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Room image / illustrated placeholder
                  if (widget.imagePath != null)
                    Image.file(
                      File(widget.imagePath!),
                      fit: BoxFit.cover,
                    )
                  else
                    _RoomPlaceholder(style: concept.style),

                  // Dark overlay for readability
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          AppColors.ink.withOpacity(0.35),
                        ],
                      ),
                    ),
                  ),

                  // ── Product hotspots ─────────────────────────
                  ...concept.products.map((p) => _ProductHotspot(
                        product: p,
                        isSelected: _selectedProduct?.id == p.id,
                        onTap: () => setState(() {
                          _selectedProduct =
                              _selectedProduct?.id == p.id ? null : p;
                        }),
                      )),

                  // Style chip
                  Positioned(
                    top: 14, left: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.bronze.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        concept.style.label.toUpperCase(),
                        style: AppTextStyles.labelSm.copyWith(
                            color: AppColors.ink,
                            fontSize: 9,
                            letterSpacing: 1.5),
                      ),
                    ),
                  ),

                  // Hotspot hint
                  Positioned(
                    top: 14, right: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.ink.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.touch_app_rounded,
                              size: 12, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text('Tap items',
                              style: AppTextStyles.bodySm
                                  .copyWith(fontSize: 10)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Concept info ───────────────────────────────────────
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + total
                  Row(
                    children: [
                      Expanded(
                        child: Text(concept.title,
                            style: AppTextStyles.displayMd
                                .copyWith(fontSize: 18)),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('TOTAL',
                              style: AppTextStyles.labelSm
                                  .copyWith(fontSize: 9)),
                          Text(concept.formattedTotal,
                              style: AppTextStyles.labelLg.copyWith(
                                  color: AppColors.bronzeLight,
                                  fontSize: 14)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    concept.description,
                    style: AppTextStyles.bodyMd.copyWith(fontSize: 12),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),

                  // Color palette
                  Row(
                    children: concept.colorPalette.take(4).map((hex) {
                      Color c;
                      try {
                        c = Color(int.parse(
                            hex.replaceFirst('#', '0xFF')));
                      } catch (_) {
                        c = AppColors.bronze;
                      }
                      return Container(
                        width: 20,
                        height: 20,
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: AppColors.surfaceBorder, width: 1),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 10),

                  // Product list — horizontal scroll
                  Expanded(
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: concept.products.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final p = concept.products[i];
                        final isActive = _selectedProduct?.id == p.id;
                        return GestureDetector(
                          onTap: () => _showProductSheet(context, p),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? AppColors.bronze.withOpacity(0.15)
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isActive
                                    ? AppColors.bronze
                                    : AppColors.surfaceBorder,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  p.name,
                                  style: AppTextStyles.labelLg
                                      .copyWith(fontSize: 11),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  p.formattedPrice,
                                  style: AppTextStyles.bodySm.copyWith(
                                      color: AppColors.bronze,
                                      fontSize: 10),
                                ),
                              ],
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
        ],
      ),
    );
  }

  void _showProductSheet(BuildContext ctx, DesignProduct product) {
    final cartBloc = ctx.read<CartBloc>();
    showModalBottomSheet(
      context: ctx,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: cartBloc,
        child: _ProductSheet(product: product),
      ),
    );
  }
}

// ── Product Hotspot ───────────────────────────────────────────────────────────
class _ProductHotspot extends StatefulWidget {
  final DesignProduct product;
  final bool isSelected;
  final VoidCallback onTap;

  const _ProductHotspot({
    required this.product,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_ProductHotspot> createState() => _ProductHotspotState();
}

class _ProductHotspotState extends State<_ProductHotspot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _pulse = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: LayoutBuilder(builder: (_, constraints) {
        final x = widget.product.positionX * constraints.maxWidth - 16;
        final y = widget.product.positionY * constraints.maxHeight - 16;

        return Stack(children: [
          Positioned(
            left: x.clamp(4, constraints.maxWidth - 36),
            top: y.clamp(4, constraints.maxHeight - 36),
            child: GestureDetector(
              onTap: widget.onTap,
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (_, __) => Stack(
                  alignment: Alignment.center,
                  children: [
                    // Pulse ring
                    Container(
                      width: 32 + _pulse.value * 8,
                      height: 32 + _pulse.value * 8,
                      decoration: BoxDecoration(
                        color: AppColors.bronze.withOpacity(
                            widget.isSelected ? 0.3 : 0.15),
                        shape: BoxShape.circle,
                      ),
                    ),
                    // Core dot
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: widget.isSelected
                            ? AppColors.bronze
                            : AppColors.cream,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.bronze,
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.bronze.withOpacity(0.4),
                            blurRadius: 8,
                          )
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          widget.isSelected
                              ? Icons.close_rounded
                              : Icons.add_rounded,
                          size: 13,
                          color: widget.isSelected
                              ? AppColors.ink
                              : AppColors.bronze,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ]);
      }),
    );
  }
}

// ── Product Bottom Sheet ──────────────────────────────────────────────────────
class _ProductSheet extends StatelessWidget {
  final DesignProduct product;
  const _ProductSheet({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          24, 20, 24, 24 + MediaQuery.of(context).padding.bottom),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36, height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: AppColors.surfaceBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Category chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.bronze.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              product.category.toUpperCase(),
              style: AppTextStyles.labelSm
                  .copyWith(color: AppColors.bronze, fontSize: 9),
            ),
          ),
          const SizedBox(height: 10),

          Text(product.name,
              style: AppTextStyles.displayMd.copyWith(fontSize: 20)),
          const SizedBox(height: 6),

          if (product.description != null)
            Text(product.description!,
                style: AppTextStyles.bodyMd, maxLines: 2,
                overflow: TextOverflow.ellipsis),

          const SizedBox(height: 16),

          Row(
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('PRICE', style: AppTextStyles.labelSm),
                Text(product.formattedPrice,
                    style: AppTextStyles.displayMd
                        .copyWith(color: AppColors.bronzeLight, fontSize: 22)),
              ]),
              const SizedBox(width: 20),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('STORE', style: AppTextStyles.labelSm),
                Text(product.store,
                    style: AppTextStyles.labelLg.copyWith(fontSize: 16)),
              ]),
            ],
          ),

          const SizedBox(height: 24),

          Row(children: [
            // View in AR
            Expanded(
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                  context.pushNamed(
                    AppRoutes.arViewer,
                    extra: {
                      'productId': product.id,
                      'productName': product.name,
                      'category': product.category,
                    },
                  );
                },
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.surfaceBorder),
                  ),
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.view_in_ar_rounded,
                            color: AppColors.bronze, size: 18),
                        const SizedBox(width: 6),
                        Text('View in AR',
                            style: AppTextStyles.labelLg
                                .copyWith(fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Add to cart
            Expanded(
              flex: 2,
              child: GestureDetector(
                onTap: () {
                  final cartItem = CartItem(
                    id: 'cart_${product.id}_${DateTime.now().millisecondsSinceEpoch}',
                    productId: product.id,
                    name: product.name,
                    category: product.category,
                    store: product.store,
                    price: product.price,
                  );
                  context.read<CartBloc>().add(CartItemAdded(cartItem));
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(
                      '${product.name} added to cart.',
                      style: const TextStyle(color: Color(0xFFF5EDD8)),
                    ),
                  ));
                },
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.bronze,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.shopping_bag_outlined,
                            color: AppColors.ink, size: 18),
                        const SizedBox(width: 8),
                        Text('Add to Cart',
                            style: AppTextStyles.button
                                .copyWith(letterSpacing: 0.5)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}

// ── Room Placeholder (when no image) ─────────────────────────────────────────
class _RoomPlaceholder extends StatelessWidget {
  final DesignStyle style;
  const _RoomPlaceholder({required this.style});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: switch (style) {
        DesignStyle.modern       => const Color(0xFF1A1612),
        DesignStyle.scandinavian => const Color(0xFF16181A),
        DesignStyle.bohemian     => const Color(0xFF1A1410),
        DesignStyle.classic      => const Color(0xFF12141A),
        DesignStyle.industrial   => const Color(0xFF141414),
      },
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.photo_size_select_actual_outlined,
                size: 40, color: AppColors.textHint),
            const SizedBox(height: 8),
            Text('Room visualization',
                style: AppTextStyles.bodyMd
                    .copyWith(color: AppColors.textHint, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
