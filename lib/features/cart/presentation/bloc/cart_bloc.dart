import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/cart_usecases.dart';
import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final GetCartItemsUseCase _getCart;
  final AddToCartUseCase _addToCart;
  final RemoveFromCartUseCase _removeFromCart;
  final UpdateQuantityUseCase _updateQty;
  final ClearCartUseCase _clearCart;
  final GetWishlistUseCase _getWishlist;
  final ToggleWishlistUseCase _toggleWishlist;

  CartBloc({
    required GetCartItemsUseCase getCart,
    required AddToCartUseCase addToCart,
    required RemoveFromCartUseCase removeFromCart,
    required UpdateQuantityUseCase updateQty,
    required ClearCartUseCase clearCart,
    required GetWishlistUseCase getWishlist,
    required ToggleWishlistUseCase toggleWishlist,
  })  : _getCart = getCart,
        _addToCart = addToCart,
        _removeFromCart = removeFromCart,
        _updateQty = updateQty,
        _clearCart = clearCart,
        _getWishlist = getWishlist,
        _toggleWishlist = toggleWishlist,
        super(const CartState()) {
    on<CartStarted>(_onStarted);
    on<CartItemAdded>(_onItemAdded);
    on<CartItemRemoved>(_onItemRemoved);
    on<CartQuantityUpdated>(_onQuantityUpdated);
    on<CartCleared>(_onCleared);
    on<WishlistToggled>(_onWishlistToggled);
    on<CartTabChanged>(_onTabChanged);
  }

  Future<void> _onStarted(CartStarted e, Emitter<CartState> emit) async {
    emit(state.copyWith(status: CartStatus.loading));
    final cartR = await _getCart();
    final wishlistR = await _getWishlist();
    cartR.fold(
      (f) => emit(state.copyWith(
          status: CartStatus.failure, errorMessage: f.message)),
      (cartItems) {
        wishlistR.fold(
          (_) => emit(state.copyWith(
              status: CartStatus.success, cartItems: cartItems)),
          (wishlistItems) => emit(state.copyWith(
              status: CartStatus.success,
              cartItems: cartItems,
              wishlistItems: wishlistItems)),
        );
      },
    );
  }

  /// FIX: Use emit.forEach / direct await instead of nested async lambdas.
  /// The nested "(_) async { ... emit(...) }" pattern causes the BLoC assertion
  /// "emit called after event handler completed" because the inner Future is
  /// not awaited by the outer Future<void>.
  Future<void> _onItemAdded(CartItemAdded e, Emitter<CartState> emit) async {
    // Optimistic: add locally first for instant UI update
    final existing = state.cartItems.indexWhere(
        (i) => i.productId == e.item.productId);

    List<dynamic> optimisticItems;
    if (existing >= 0) {
      optimisticItems = List.from(state.cartItems);
      optimisticItems[existing] = state.cartItems[existing].copyWith(
          quantity: state.cartItems[existing].quantity + 1);
    } else {
      optimisticItems = [...state.cartItems, e.item];
    }

    emit(state.copyWith(
        status: CartStatus.success,
        cartItems: List.from(optimisticItems),
        clearError: true));

    // Then persist and re-sync
    final result = await _addToCart(e.item);
    await result.fold(
      (f) async {
        emit(state.copyWith(errorMessage: f.message));
      },
      (_) async {
        final refreshed = await _getCart();
        refreshed.fold(
          (_) {},
          (items) => emit(state.copyWith(
              status: CartStatus.success, cartItems: items, clearError: true)),
        );
      },
    );
  }

  Future<void> _onItemRemoved(
      CartItemRemoved e, Emitter<CartState> emit) async {
    // Optimistic remove
    emit(state.copyWith(
        status: CartStatus.success,
        cartItems:
            state.cartItems.where((i) => i.id != e.cartItemId).toList()));

    final result = await _removeFromCart(e.cartItemId);
    await result.fold(
      (f) async {
        emit(state.copyWith(errorMessage: f.message));
      },
      (_) async {
        final refreshed = await _getCart();
        refreshed.fold(
          (_) {},
          (items) => emit(state.copyWith(
              status: CartStatus.success, cartItems: items)),
        );
      },
    );
  }

  Future<void> _onQuantityUpdated(
      CartQuantityUpdated e, Emitter<CartState> emit) async {
    if (e.quantity <= 0) {
      add(CartItemRemoved(e.cartItemId));
      return;
    }

    // Optimistic update
    final updated = state.cartItems.map((i) {
      if (i.id == e.cartItemId) return i.copyWith(quantity: e.quantity);
      return i;
    }).toList();
    emit(state.copyWith(status: CartStatus.success, cartItems: updated));

    final result = await _updateQty(e.cartItemId, e.quantity);
    await result.fold(
      (f) async {
        emit(state.copyWith(errorMessage: f.message));
      },
      (_) async {
        final refreshed = await _getCart();
        refreshed.fold(
          (_) {},
          (items) => emit(state.copyWith(
              status: CartStatus.success, cartItems: items)),
        );
      },
    );
  }

  Future<void> _onCleared(CartCleared e, Emitter<CartState> emit) async {
    await _clearCart();
    emit(state.copyWith(
        status: CartStatus.success, cartItems: [], clearError: true));
  }

  Future<void> _onWishlistToggled(
      WishlistToggled e, Emitter<CartState> emit) async {
    // Optimistic toggle
    final isAlreadyWishlisted =
        state.wishlistItems.any((i) => i.productId == e.item.productId);
    final optimisticWishlist = isAlreadyWishlisted
        ? state.wishlistItems
            .where((i) => i.productId != e.item.productId)
            .toList()
        : [...state.wishlistItems, e.item];

    emit(state.copyWith(
        status: CartStatus.success, wishlistItems: optimisticWishlist));

    await _toggleWishlist(e.item);

    final refreshed = await _getWishlist();
    refreshed.fold(
      (_) {},
      (items) =>
          emit(state.copyWith(status: CartStatus.success, wishlistItems: items)),
    );
  }

  void _onTabChanged(CartTabChanged e, Emitter<CartState> emit) {
    emit(state.copyWith(activeTab: e.tabIndex));
  }
}
