import 'package:flutter/material.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../cart/presentation/bloc/cart_event.dart';
import '../../../cart/presentation/bloc/cart_state.dart';
import '../../../../core/utils/product_to_cart.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_state.dart';
import '../widgets/category_tab_bar.dart';
import '../widgets/featured_room_card.dart';
import '../widgets/home_header.dart';
import '../widgets/home_skeleton.dart';
import '../widgets/product_card.dart';
import '../widgets/product_detail_sheet.dart';
import '../widgets/section_header.dart';

class HomeTab extends StatelessWidget {
  final String? userName;
  final VoidCallback? onNavigateToExplore;
  const HomeTab({super.key, this.userName, this.onNavigateToExplore});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state.isLoading || state.status == HomeStatus.initial) {
          return const HomeSkeleton();
        }

        if (state.status == HomeStatus.failure) {
          return _ErrorView(
            message: state.errorMessage ?? 'Something went wrong.',
            onRetry: () =>
                context.read<HomeBloc>().add(const HomeRefreshed()),
          );
        }

        return BlocBuilder<CartBloc, CartState>(
          builder: (ctx, cartState) {
            return RefreshIndicator(
              color: AppColors.bronze,
              backgroundColor: AppColors.surfaceElevated,
              onRefresh: () async =>
                  context.read<HomeBloc>().add(const HomeRefreshed()),
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  // ── App Bar ─────────────────────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 16, bottom: 24),
                      child: HomeHeader(
                        userName: userName,
                        onScanTap: () =>
                            context.pushNamed(AppRoutes.roomScan),
                        onNotificationTap: () {},
                      ),
                    ),
                  ),

                  // ── Featured Rooms ───────────────────────────────────────
                  if (state.featuredRooms.isNotEmpty) ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: SectionHeader(
                          title: 'Featured Rooms',
                          actionLabel: 'See all',
                          onAction: () {
                            if (onNavigateToExplore != null) {
                              onNavigateToExplore!();
                            }
                          },
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 16)),
                    SliverToBoxAdapter(
                      child: LayoutBuilder(
                        builder: (ctx2, constraints) {
                          final h = (MediaQuery.of(ctx2).size.height * 0.22)
                              .clamp(150.0, 200.0);
                          return SizedBox(
                            height: h,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24),
                              itemCount: state.featuredRooms.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 16),
                              itemBuilder: (_, i) {
                                final room = state.featuredRooms[i];
                                final roomWishlisted = room.productIds.isNotEmpty &&
                                    room.productIds.every((id) =>
                                        cartState.wishlistItems.any((item) => item.productId == id));
                                return FeaturedRoomCard(
                                  room: room,
                                  isWishlisted: roomWishlisted,
                                  onTap: () {},
                                  onWishlist: () {
                                    final roomProducts = state.products
                                        .where((p) => room.productIds.contains(p.id))
                                        .toList();
                                    
                                    for (final p in roomProducts) {
                                      final isWishlisted = cartState.wishlistItems.any((item) => item.productId == p.id);
                                      if (roomWishlisted) {
                                        // If the room is currently wishlisted, remove all items
                                        if (isWishlisted) {
                                          ctx.read<CartBloc>().add(WishlistToggled(productToCartItem(p)));
                                        }
                                      } else {
                                        // If the room is not fully wishlisted, add missing items
                                        if (!isWishlisted) {
                                          ctx.read<CartBloc>().add(WishlistToggled(productToCartItem(p)));
                                        }
                                      }
                                    }
                                  },
                                  onAddToCart: () {
                                    // Add all products of the room to cart
                                    final roomProducts = state.products
                                        .where((p) =>
                                            room.productIds.contains(p.id))
                                        .toList();
                                    for (final p in roomProducts) {
                                      ctx.read<CartBloc>().add(
                                          CartItemAdded(
                                              productToCartItem(p)));
                                    }
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(SnackBar(
                                      content: Text(
                                        '${room.title} items added to cart!',
                                        style: AppTextStyles.bodyMd.copyWith(
                                            color: AppColors.textPrimary),
                                      ),
                                    ));
                                    context.pushNamed(AppRoutes.cart);
                                  },
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 32)),
                  ],

                  // ── Category Tabs ────────────────────────────────────────
                  SliverToBoxAdapter(
                    child: CategoryTabBar(
                      categories: state.categories.isEmpty
                          ? ['All', 'Sofas', 'Chairs', 'Tables', 'Lighting']
                          : state.categories,
                      selected: state.selectedCategory,
                      onSelected: (cat) => context
                          .read<HomeBloc>()
                          .add(HomeCategoryChanged(cat)),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 24)),

                  // ── Trending Products ────────────────────────────────────
                  if (state.products.isNotEmpty) ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 24),
                        child: SectionHeader(
                          title: state.selectedCategory == 'All'
                              ? 'Trending Now'
                              : state.selectedCategory,
                          actionLabel: 'See all',
                          onAction: () {
                            if (onNavigateToExplore != null) {
                              onNavigateToExplore!();
                            }
                          },
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 16)),
                    SliverToBoxAdapter(
                      child: LayoutBuilder(
                        builder: (ctx3, constraints) {
                          final h = (MediaQuery.of(ctx3).size.height * 0.36)
                              .clamp(240.0, 320.0);
                          return SizedBox(
                            height: h,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24),
                              itemCount: state.products.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 16),
                              itemBuilder: (_, i) {
                                final p = state.products[i];
                                final isWishlisted = cartState.wishlistItems
                                    .any((item) =>
                                        item.productId == p.id);
                                return ProductCard(
                                  product: p,
                                  isWishlisted: isWishlisted,
                                  onTap: () => showProductDetailSheet(
                                      context, p),
                                  onAddToCart: () {
                                    ctx.read<CartBloc>().add(
                                        CartItemAdded(
                                            productToCartItem(p)));
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(SnackBar(
                                      content: Text(
                                        '${p.name} added to cart.',
                                        style: AppTextStyles.bodyMd.copyWith(
                                            color: AppColors.textPrimary),
                                      ),
                                    ));
                                    context.pushNamed(AppRoutes.cart);
                                  },
                                  onWishlist: () =>
                                      ctx.read<CartBloc>().add(
                                          WishlistToggled(
                                              productToCartItem(p))),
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
                            ),
                          );
                        },
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 28)),
                  ],

                  // ── Style Inspiration banner ─────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: _AIBanner(
                        onTap: () =>
                            context.pushNamed(AppRoutes.roomScan),
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 112)),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// ── AI Banner ─────────────────────────────────────────────────────────────────
class _AIBanner extends StatelessWidget {
  final VoidCallback? onTap;
  const _AIBanner({this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.inkMid,
              AppColors.bronze.withOpacity(0.22),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: AppColors.bronze.withOpacity(0.25), width: 1),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.bronze.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'AI POWERED',
                      style: AppTextStyles.labelSm.copyWith(
                        color: AppColors.bronzeLight,
                        fontSize: 9,
                        letterSpacing: 2.0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Generate your\nperfect room design',
                    style: AppTextStyles.displayMd.copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Scan once. Get 3 full designs tailored to your style and budget.',
                    style: AppTextStyles.bodyMd.copyWith(fontSize: 12),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Text(
                        'Try it now',
                        style: AppTextStyles.labelLg.copyWith(
                          color: AppColors.bronzeLight,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.arrow_forward_rounded,
                          size: 14, color: AppColors.bronzeLight),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.bronze.withOpacity(0.1),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                    color: AppColors.bronze.withOpacity(0.2), width: 1),
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                size: 32,
                color: AppColors.bronze,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Error View ────────────────────────────────────────────────────────────────
class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded,
                size: 48, color: AppColors.textHint),
            const SizedBox(height: 16),
            Text(message,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMd),
            const SizedBox(height: 20),
            TextButton(
              onPressed: onRetry,
              child: Text('Try again',
                  style: AppTextStyles.labelLg
                      .copyWith(color: AppColors.bronze)),
            ),
          ],
        ),
      ),
    );
  }
}
