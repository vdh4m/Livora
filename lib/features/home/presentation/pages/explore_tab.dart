import 'package:flutter/material.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../cart/presentation/bloc/cart_event.dart';
import '../../../cart/presentation/bloc/cart_state.dart';
import '../../../../core/utils/product_to_cart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/product.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_state.dart';
import '../widgets/category_tab_bar.dart';
import '../widgets/product_card.dart';
import '../widgets/product_detail_sheet.dart';

class ExploreTab extends StatefulWidget {
  const ExploreTab({super.key});

  @override
  State<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<ExploreTab> {
  final _searchCtrl = TextEditingController();
  double _maxBudget = 50000;
  bool _showFilters = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Product> _filtered(List<Product> products) {
    final q = _searchCtrl.text.toLowerCase().trim();
    return products.where((p) {
      final matchQ = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.store.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q);
      return matchQ && p.price <= _maxBudget;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final screenW = mq.size.width;
    final crossCount = screenW < 360 ? 1 : (screenW >= 600 ? 3 : 2);
    final cardH = screenW < 360 ? 260.0 : 290.0;

    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        final filtered = _filtered(state.products);

        return BlocBuilder<CartBloc, CartState>(
          builder: (ctx, cartState) {
            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Search + filter ─────────────────────────────────
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                        child: Row(children: [
                          Expanded(child: _SearchBar(
                            controller: _searchCtrl,
                            onChanged: (_) => setState(() {}),
                          )),
                          const SizedBox(width: 10),
                          _FilterBtn(
                            active: _showFilters,
                            onTap: () => setState(() => _showFilters = !_showFilters),
                          ),
                        ]),
                      ),

                      // ── Filter panel ─────────────────────────────────────
                      AnimatedSize(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
                        child: _showFilters
                            ? _FilterPanel(
                                maxBudget: _maxBudget,
                                onChanged: (v) => setState(() => _maxBudget = v),
                              )
                            : const SizedBox.shrink(),
                      ),

                      const SizedBox(height: 10),

                      // ── Category tabs ────────────────────────────────────
                      CategoryTabBar(
                        categories: state.categories.isEmpty
                            ? ['All', 'Sofas', 'Chairs', 'Tables', 'Lighting', 'Storage']
                            : state.categories,
                        selected: state.selectedCategory,
                        onSelected: (cat) =>
                            context.read<HomeBloc>().add(HomeCategoryChanged(cat)),
                      ),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                        child: Text(
                          '${filtered.length} item${filtered.length == 1 ? '' : 's'}',
                          style: AppTextStyles.bodySm
                              .copyWith(color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Grid / Empty State ──────────────────────────────────
                if (filtered.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _Empty(query: _searchCtrl.text),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossCount,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        mainAxisExtent: cardH,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (ctxBuilder, i) {
                          final p = filtered[i];
                          final isWishlisted = cartState.wishlistItems
                              .any((item) => item.productId == p.id);
                          return ProductCard(
                            product: p,
                            isWishlisted: isWishlisted,
                            onTap: () =>
                                showProductDetailSheet(context, p),
                            onAddToCart: () {
                              ctx.read<CartBloc>().add(
                                  CartItemAdded(productToCartItem(p)));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${p.name} added to cart.',
                                    style: AppTextStyles.bodyMd.copyWith(
                                        color: AppColors.textPrimary),
                                  ),
                                ),
                              );
                              context.pushNamed(AppRoutes.cart);
                            },
                            onWishlist: () =>
                                ctx.read<CartBloc>().add(
                                    WishlistToggled(productToCartItem(p))),
                            onViewAR: () => context.pushNamed(
                              AppRoutes.arViewer,
                              extra: {
                                'productId': p.id,
                                'productName': p.name,
                                'category': p.category,
                                'imageUrl': p.imageUrl,
                              },
                            ),
                          );
                        },
                        childCount: filtered.length,
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

// ── Search Bar ────────────────────────────────────────────────────────────────
class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  const _SearchBar({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Row(children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Icon(Icons.search_rounded,
              color: AppColors.textSecondary, size: 20),
        ),
        Expanded(
          child: TextField(
            controller: controller,
            style: const TextStyle(
                color: AppColors.textPrimary, fontSize: 14),
            cursorColor: AppColors.bronze,
            onChanged: onChanged,
            decoration: InputDecoration(
              hintText: 'Search furniture, stores...',
              hintStyle: TextStyle(
                  color: AppColors.textHint.withOpacity(0.7), fontSize: 13),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
              filled: false,
            ),
          ),
        ),
        if (controller.text.isNotEmpty)
          GestureDetector(
            onTap: () { controller.clear(); onChanged(''); },
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Icon(Icons.close_rounded,
                  color: AppColors.textSecondary, size: 18),
            ),
          ),
      ]),
    );
  }
}

// ── Filter Button ─────────────────────────────────────────────────────────────
class _FilterBtn extends StatelessWidget {
  final bool active;
  final VoidCallback onTap;
  const _FilterBtn({required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 48, height: 48,
        decoration: BoxDecoration(
          color: active ? AppColors.bronze : AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: active ? AppColors.bronze : AppColors.surfaceBorder),
        ),
        child: Icon(Icons.tune_rounded, size: 20,
            color: active ? AppColors.ink : AppColors.textSecondary),
      ),
    );
  }
}

// ── Filter Panel ──────────────────────────────────────────────────────────────
class _FilterPanel extends StatelessWidget {
  final double maxBudget;
  final ValueChanged<double> onChanged;
  const _FilterPanel({required this.maxBudget, required this.onChanged});

  String _fmt(double v) => v
      .toStringAsFixed(0)
      .replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},');

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Max Budget',
                  style: AppTextStyles.labelLg.copyWith(fontSize: 13)),
              Text('${_fmt(maxBudget)} EGP',
                  style: AppTextStyles.labelMd
                      .copyWith(color: AppColors.bronzeLight)),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.bronze,
              inactiveTrackColor: AppColors.surfaceBorder,
              thumbColor: AppColors.bronzeLight,
              overlayColor: AppColors.bronze.withOpacity(0.12),
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            ),
            child: Slider(
              value: maxBudget,
              min: 500,
              max: 100000,
              divisions: 199,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Empty State ───────────────────────────────────────────────────────────────
class _Empty extends StatelessWidget {
  final String query;
  const _Empty({required this.query});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off_rounded,
                size: 48, color: AppColors.textHint),
            const SizedBox(height: 14),
            Text(
              query.isNotEmpty ? 'No results for "$query"' : 'No products found',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMd,
            ),
            const SizedBox(height: 6),
            const Text('Try adjusting your filters or budget.',
                textAlign: TextAlign.center, style: AppTextStyles.bodySm),
          ],
        ),
      ),
    );
  }
}
