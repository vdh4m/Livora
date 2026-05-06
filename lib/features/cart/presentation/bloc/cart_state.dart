import 'package:equatable/equatable.dart';
import '../../domain/entities/cart_item.dart';

enum CartStatus { initial, loading, success, failure }

class CartState extends Equatable {
  final CartStatus status;
  final List<CartItem> cartItems;
  final List<CartItem> wishlistItems;
  final int activeTab;          // 0=cart, 1=wishlist
  final String? errorMessage;
  final double maxBudget;

  const CartState({
    this.status = CartStatus.initial,
    this.cartItems = const [],
    this.wishlistItems = const [],
    this.activeTab = 0,
    this.errorMessage,
    this.maxBudget = 50000,
  });

  // ── Computed ───────────────────────────────────────────────────────────────
  double get cartTotal =>
      cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);

  int get itemCount => cartItems.fold(0, (sum, item) => sum + item.quantity);

  double get budgetUsedFraction =>
      maxBudget > 0 ? (cartTotal / maxBudget).clamp(0.0, 1.0) : 0.0;

  bool get isOverBudget => cartTotal > maxBudget;

  String get formattedTotal {
    final f = cartTotal.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return '$f EGP';
  }

  String get formattedBudget {
    final f = maxBudget.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return '$f EGP';
  }

  CartState copyWith({
    CartStatus? status,
    List<CartItem>? cartItems,
    List<CartItem>? wishlistItems,
    int? activeTab,
    String? errorMessage,
    double? maxBudget,
    bool clearError = false,
  }) {
    return CartState(
      status: status ?? this.status,
      cartItems: cartItems ?? this.cartItems,
      wishlistItems: wishlistItems ?? this.wishlistItems,
      activeTab: activeTab ?? this.activeTab,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      maxBudget: maxBudget ?? this.maxBudget,
    );
  }

  @override
  List<Object?> get props => [
        status, cartItems, wishlistItems, activeTab, errorMessage, maxBudget,
      ];
}
