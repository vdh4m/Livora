import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../injection/injection_container.dart';
import '../bloc/cart_bloc.dart';
import '../bloc/cart_event.dart';
import '../bloc/cart_state.dart';
import '../widgets/budget_tracker_bar.dart';
import '../widgets/cart_item_tile.dart';
import '../../domain/entities/cart_item.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Try to use existing CartBloc from ancestor tree (when navigated from HomeScreen)
    // If not available, create a new one
    CartBloc? existingBloc;
    try {
      existingBloc = context.read<CartBloc>();
    } catch (_) {}

    if (existingBloc != null) {
      return const _CartView();
    }

    final bloc = sl<CartBloc>();
    if (bloc.state.status == CartStatus.initial) {
      bloc.add(const CartStarted());
    }

    return BlocProvider.value(
      value: bloc,
      child: const _CartView(),
    );
  }
}


class _CartView extends StatelessWidget {
  const _CartView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.ink,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                // ── Header ─────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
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
                      Expanded(
                        child: Text(
                          'My Cart',
                          style: AppTextStyles.displayMd.copyWith(fontSize: 22),
                        ),
                      ),
                      // Item count badge
                      if (state.itemCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.bronze,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${state.itemCount} item${state.itemCount > 1 ? 's' : ''}',
                            style: AppTextStyles.labelSm.copyWith(
                                color: AppColors.ink, fontSize: 11),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ── Tabs ───────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _TabBar(
                    activeTab: state.activeTab,
                    cartCount: state.cartItems.length,
                    wishlistCount: state.wishlistItems.length,
                    onTap: (i) => context
                        .read<CartBloc>()
                        .add(CartTabChanged(i)),
                  ),
                ),

                const SizedBox(height: 16),

                // ── Content ────────────────────────────────────
                Expanded(
                  child: state.activeTab == 0
                      ? _CartTab(state: state)
                      : _WishlistTab(state: state),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Tab bar ───────────────────────────────────────────────────────────────────
class _TabBar extends StatelessWidget {
  final int activeTab;
  final int cartCount;
  final int wishlistCount;
  final ValueChanged<int> onTap;

  const _TabBar({
    required this.activeTab,
    required this.cartCount,
    required this.wishlistCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Row(
        children: [
          _TabBtn(
            label: 'Cart',
            count: cartCount,
            isActive: activeTab == 0,
            onTap: () => onTap(0),
          ),
          _TabBtn(
            label: 'Wishlist',
            count: wishlistCount,
            isActive: activeTab == 1,
            onTap: () => onTap(1),
          ),
        ],
      ),
    );
  }
}

class _TabBtn extends StatelessWidget {
  final String label;
  final int count;
  final bool isActive;
  final VoidCallback onTap;
  const _TabBtn({
    required this.label,
    required this.count,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isActive ? AppColors.bronze : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: AppTextStyles.labelLg.copyWith(
                    color: isActive ? AppColors.ink : AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                if (count > 0) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: isActive
                          ? AppColors.ink.withOpacity(0.2)
                          : AppColors.surfaceBorder,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$count',
                      style: AppTextStyles.bodySm.copyWith(
                        color: isActive ? AppColors.ink : AppColors.textSecondary,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Cart Tab ──────────────────────────────────────────────────────────────────
class _CartTab extends StatelessWidget {
  final CartState state;
  const _CartTab({required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.cartItems.isEmpty) {
      return const _EmptyState(
        icon: Icons.shopping_bag_outlined,
        title: 'Your cart is empty',
        subtitle: 'Add furniture from the catalog or your AI designs.',
      );
    }

    return Column(
      children: [
        // Budget tracker
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: BudgetTrackerBar(
            fraction: state.budgetUsedFraction,
            spent: state.formattedTotal,
            budget: state.formattedBudget,
            isOverBudget: state.isOverBudget,
          ),
        ),

        // Item list
        Expanded(
          child: ListView.separated(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            itemCount: state.cartItems.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final item = state.cartItems[i];
              return CartItemTile(
                item: item,
                onRemove: () => context
                    .read<CartBloc>()
                    .add(CartItemRemoved(item.id)),
                onIncrement: () => context
                    .read<CartBloc>()
                    .add(CartQuantityUpdated(item.id, item.quantity + 1)),
                onDecrement: () => context
                    .read<CartBloc>()
                    .add(CartQuantityUpdated(item.id, item.quantity - 1)),
              );
            },
          ),
        ),

        // Checkout bar
        _CheckoutBar(state: state),
      ],
    );
  }
}

// ── Checkout bar ──────────────────────────────────────────────────────────────
class _CheckoutBar extends StatelessWidget {
  final CartState state;
  const _CheckoutBar({required this.state});

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);

    return Container(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + mq.padding.bottom),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(
            top: BorderSide(color: AppColors.surfaceBorder, width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('TOTAL',
                  style: AppTextStyles.labelSm.copyWith(fontSize: 10)),
              Text(
                state.formattedTotal,
                style: AppTextStyles.displayMd.copyWith(
                    fontSize: 20, color: AppColors.bronzeLight),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: GestureDetector(
              onTap: () => _showCheckoutSheet(context, state),
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.bronzeDark, AppColors.bronzeLight],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.bronze.withOpacity(0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    'Checkout',
                    style: AppTextStyles.button.copyWith(letterSpacing: 0.6),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCheckoutSheet(BuildContext context, CartState state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<CartBloc>(),
        child: _CheckoutSheet(state: state),
      ),
    );
  }
}

// ── Checkout Sheet ────────────────────────────────────────────────────────────
class _CheckoutSheet extends StatelessWidget {
  final CartState state;
  const _CheckoutSheet({required this.state});

  Future<void> _openUrl(BuildContext context, String urlString) async {
    final url = Uri.tryParse(urlString);
    if (url != null && await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open the product link.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    // Group items by store
    final stores = <String, List<CartItem>>{};
    for (final item in state.cartItems) {
      stores.putIfAbsent(item.store, () => []).add(item);
    }

    return Container(
      padding:
          EdgeInsets.fromLTRB(24, 20, 24, 24 + mq.padding.bottom),
      constraints: BoxConstraints(
          maxHeight: mq.size.height * 0.82),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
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

          Text('Order Summary',
              style: AppTextStyles.displayMd.copyWith(fontSize: 20)),
          const SizedBox(height: 4),
          Text(
            '${state.cartItems.length} items from ${stores.length} store${stores.length > 1 ? 's' : ''}',
            style: AppTextStyles.bodyMd,
          ),
          const SizedBox(height: 20),

          // Store groups
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: stores.entries.map((entry) {
                final storeTotal = entry.value
                    .fold(0.0, (s, i) => s + i.totalPrice);
                final fmt = storeTotal.toStringAsFixed(0).replaceAllMapped(
                  RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                  (m) => '${m[1]},',
                );
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.surfaceBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(entry.key,
                              style: AppTextStyles.labelLg.copyWith(
                                  fontSize: 15)),
                          Text('$fmt EGP',
                              style: AppTextStyles.labelLg.copyWith(
                                  color: AppColors.bronzeLight,
                                  fontSize: 14)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ...entry.value.map((item) {
                        // We will use a mock link if product doesn't have one in DB yet.
                        // The actual JSON from IKEA often includes the URL, but if it's missing, fallback to search.
                        final link = 'https://www.ikea.com/eg/en/search/?q=${Uri.encodeComponent(item.name)}';
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: GestureDetector(
                            onTap: () => _openUrl(context, link),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: AppColors.bronze.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.bronze.withOpacity(0.3)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.shopping_cart_checkout_rounded,
                                      size: 16, color: AppColors.bronze),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Buy ${item.name} ×${item.quantity}',
                                      style: AppTextStyles.labelLg
                                          .copyWith(fontSize: 13, color: AppColors.textPrimary),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const Icon(Icons.open_in_new_rounded,
                                      size: 16, color: AppColors.bronze),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 16),

          // Grand total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Grand Total',
                  style: AppTextStyles.labelLg.copyWith(fontSize: 15)),
              Text(
                state.formattedTotal,
                style: AppTextStyles.displayMd.copyWith(
                    fontSize: 22, color: AppColors.bronzeLight),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Clear cart button
          GestureDetector(
            onTap: () {
              context.read<CartBloc>().add(const CartCleared());
              Navigator.of(context).pop();
            },
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.surfaceBorder),
              ),
              child: Center(
                child: Text(
                  'Clear Cart',
                  style: AppTextStyles.labelLg.copyWith(
                      color: AppColors.error, fontSize: 13),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Wishlist Tab ──────────────────────────────────────────────────────────────
class _WishlistTab extends StatelessWidget {
  final CartState state;
  const _WishlistTab({required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.wishlistItems.isEmpty) {
      return const _EmptyState(
        icon: Icons.favorite_outline_rounded,
        title: 'No saved items',
        subtitle: 'Tap the heart on any product to save it here.',
      );
    }

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      itemCount: state.wishlistItems.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final item = state.wishlistItems[i];
        return _WishlistTile(
          item: item,
          onAddToCart: () {
            context.read<CartBloc>().add(CartItemAdded(item));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '${item.name} added to cart.',
                  style: AppTextStyles.bodyMd
                      .copyWith(color: AppColors.textPrimary),
                ),
              ),
            );
          },
          onRemove: () => context
              .read<CartBloc>()
              .add(WishlistToggled(item)),
        );
      },
    );
  }
}

class _WishlistTile extends StatelessWidget {
  final CartItem item;
  final VoidCallback onAddToCart;
  final VoidCallback onRemove;
  const _WishlistTile({
    required this.item,
    required this.onAddToCart,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.inkMid,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.home_outlined,
                color: AppColors.bronze, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name,
                    style: AppTextStyles.labelLg.copyWith(fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 3),
                Text(item.formattedPrice,
                    style: AppTextStyles.bodySm.copyWith(
                        color: AppColors.bronzeLight, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Add to cart
          GestureDetector(
            onTap: onAddToCart,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.bronze,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('Add',
                  style: AppTextStyles.button
                      .copyWith(fontSize: 12, letterSpacing: 0.3)),
            ),
          ),
          const SizedBox(width: 8),
          // Remove
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.favorite_rounded,
                color: AppColors.error, size: 20),
          ),
        ],
      ),
    );
  }
}

// ── Empty State ───────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.textHint),
            const SizedBox(height: 16),
            Text(title,
                style: AppTextStyles.displayMd.copyWith(fontSize: 18),
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(subtitle,
                style: AppTextStyles.bodyMd,
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
