import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/product_to_cart.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../cart/presentation/bloc/cart_event.dart';
import '../../../cart/presentation/bloc/cart_state.dart';
import '../../domain/entities/product.dart';
import '../../../pro/presentation/bloc/pro_bloc.dart';
import '../../../pro/presentation/bloc/pro_event.dart';
import '../../../pro/presentation/bloc/pro_state.dart';
import '../../../pro/domain/entities/client_project.dart';
import '../../../../injection/injection_container.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Cached designer role — populated once at app start via [warmDesignerRoleCache]
bool? _cachedIsDesigner;

/// Call this at app start to pre-warm the cache so the folder icon
/// appears instantly with zero delay when a product sheet is first opened.
Future<void> warmDesignerRoleCache() async {
  if (_cachedIsDesigner != null) return;
  try {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) { _cachedIsDesigner = false; return; }
    final doc = await FirebaseFirestore.instance
        .collection('users').doc(user.uid).get();
    _cachedIsDesigner = doc.data()?['role'] == 'designer';
  } catch (_) {
    _cachedIsDesigner = false;
  }
}

/// Shows a bottom sheet with product details, wishlist toggle, and add-to-cart.
void showProductDetailSheet(BuildContext context, Product product) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) => MultiBlocProvider(
      providers: [
        BlocProvider.value(value: context.read<CartBloc>()),
        BlocProvider.value(value: sl<ProBloc>()),
      ],
      child: _ProductDetailSheet(
        product: product,
        isDesigner: _cachedIsDesigner ?? false,
      ),
    ),
  );
}

class _ProductDetailSheet extends StatelessWidget {
  final Product product;
  final bool isDesigner;
  const _ProductDetailSheet({required this.product, this.isDesigner = false});

  void _showWorkspaceSelector(BuildContext context, List<ClientProject> projects) {
    // Capture ProBloc BEFORE showing the new modal (so it's safe after nav)
    final proBloc = context.read<ProBloc>();
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (modalCtx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              Text('Save to Workspace',
                  style: AppTextStyles.displayMd.copyWith(fontSize: 18)),
              const SizedBox(height: 16),
              ...projects.map((p) {
                final hasProduct = p.productIds.contains(product.id);
                return ListTile(
                  leading: const Icon(Icons.folder_rounded, color: AppColors.bronze),
                  title: Text(p.clientName, style: AppTextStyles.labelMd),
                  subtitle: Text(p.roomStyle, style: AppTextStyles.bodySm),
                  trailing: hasProduct
                      ? const Icon(Icons.check_circle_rounded, color: AppColors.bronze)
                      : const Icon(Icons.add_circle_outline_rounded, color: AppColors.textSecondary),
                  onTap: () {
                    Navigator.pop(modalCtx); // close modal first
                    if (!hasProduct) {
                      final updated = p.copyWith(
                        productIds: List<String>.from(p.productIds)..add(product.id),
                        spentBudget: p.spentBudget + product.price,
                      );
                      proBloc.add(ProProjectUpdated(updated)); // use captured ref
                      scaffoldMessenger.showSnackBar(
                        SnackBar(content: Text('✅ Added to ${p.clientName}')),
                      );
                    }
                  },
                );
              }),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, cartState) {
        final isWishlisted =
            cartState.wishlistItems.any((i) => i.productId == product.id);
        final inCart =
            cartState.cartItems.any((i) => i.productId == product.id);

        return Container(
          padding: EdgeInsets.fromLTRB(
              24, 0, 24, 24 + MediaQuery.of(context).padding.bottom),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Product image
              if (product.imageUrl.isNotEmpty && product.imageUrl.startsWith('http'))
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    height: 180,
                    width: double.infinity,
                    child: Image.network(
                      product.imageUrl,
                      fit: BoxFit.contain,
                      color: Colors.white,
                      colorBlendMode: BlendMode.modulate,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.inkMid,
                        height: 180,
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 16),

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
                    style: AppTextStyles.bodyMd,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis),

              const SizedBox(height: 16),

              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('PRICE', style: AppTextStyles.labelSm),
                      Text(product.formattedPrice,
                          style: AppTextStyles.displayMd.copyWith(
                              color: AppColors.bronzeLight, fontSize: 22)),
                    ],
                  ),
                  const SizedBox(width: 24),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('STORE', style: AppTextStyles.labelSm),
                      Text(product.store,
                          style: AppTextStyles.labelLg.copyWith(fontSize: 16)),
                    ],
                  ),
                  if (product.rating != null) ...[
                    const SizedBox(width: 24),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('RATING', style: AppTextStyles.labelSm),
                        Row(
                          children: [
                            const Icon(Icons.star_rounded,
                                size: 14, color: AppColors.bronze),
                            const SizedBox(width: 3),
                            Text(product.rating!.toStringAsFixed(1),
                                style: AppTextStyles.labelLg
                                    .copyWith(fontSize: 14)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 20),

              // ── Row 1: icon buttons ───────────────────────────────
              Row(
                children: [
                  // Wishlist toggle
                  GestureDetector(
                    onTap: () {
                      context.read<CartBloc>().add(
                          WishlistToggled(productToCartItem(product)));
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: isWishlisted
                            ? AppColors.error.withOpacity(0.12)
                            : AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isWishlisted
                              ? AppColors.error.withOpacity(0.3)
                              : AppColors.surfaceBorder,
                        ),
                      ),
                      child: Icon(
                        isWishlisted
                            ? Icons.favorite_rounded
                            : Icons.favorite_outline_rounded,
                        color: isWishlisted
                            ? AppColors.error
                            : AppColors.textSecondary,
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // View on website
                  if (product.productUrl != null &&
                      product.productUrl!.isNotEmpty)
                    GestureDetector(
                      onTap: () async {
                        final url = Uri.parse(product.productUrl!);
                        if (await canLaunchUrl(url)) {
                          await launchUrl(url,
                              mode: LaunchMode.externalApplication);
                        }
                      },
                      child: Container(
                        width: 52,
                        height: 52,
                        margin: const EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.surfaceBorder),
                        ),
                        child: const Icon(
                          Icons.open_in_new_rounded,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                      ),
                    ),

                  // Save to Workspace — Designers only
                  if (isDesigner)
                    BlocBuilder<ProBloc, ProState>(
                      builder: (context, proState) {
                        if (proState.projects.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        return GestureDetector(
                          onTap: () => _showWorkspaceSelector(
                              context, proState.projects),
                          child: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(14),
                              border:
                                  Border.all(color: AppColors.surfaceBorder),
                            ),
                            child: const Icon(
                              Icons.folder_special_outlined,
                              color: AppColors.bronze,
                              size: 22,
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),

              const SizedBox(height: 10),

              // ── Row 2: AR + Add to Cart ────────────────────────────────
              Row(
                children: [
                  // AR Viewer button
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        context.pop();
                        context.pushNamed(
                          AppRoutes.arViewer,
                          extra: {
                            'productId': product.id,
                            'productName': product.name,
                            'category': product.category,
                            'imageUrl': product.imageUrl,
                          },
                        );
                      },
                      child: Container(
                        height: 52,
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
                              const SizedBox(width: 8),
                              Text('AR',
                                  style: AppTextStyles.button.copyWith(
                                    color: AppColors.textPrimary,
                                    fontSize: 14,
                                  )),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Add to Cart button
                  Expanded(
                    flex: 2,
                    child: GestureDetector(
                      onTap: () {
                        context.read<CartBloc>().add(
                              CartItemAdded(productToCartItem(product)),
                            );
                        context.pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${product.name} added to cart.',
                              style: AppTextStyles.bodyMd
                                  .copyWith(color: AppColors.textPrimary),
                            ),
                          ),
                        );
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 52,
                        decoration: BoxDecoration(
                          color: inCart
                              ? AppColors.bronze.withOpacity(0.7)
                              : AppColors.bronze,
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
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.shopping_bag_outlined,
                                  color: AppColors.ink, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                inCart ? 'Add Another' : 'Add to Cart',
                                style: AppTextStyles.button
                                    .copyWith(letterSpacing: 0.5),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
}
}