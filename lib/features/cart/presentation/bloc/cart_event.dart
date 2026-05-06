// ── cart_event.dart ───────────────────────────────────────────────────────────
import 'package:equatable/equatable.dart';
import '../../domain/entities/cart_item.dart';

abstract class CartEvent extends Equatable {
  const CartEvent();
  @override
  List<Object?> get props => [];
}

class CartStarted extends CartEvent {
  const CartStarted();
}

class CartItemAdded extends CartEvent {
  final CartItem item;
  const CartItemAdded(this.item);
  @override
  List<Object?> get props => [item];
}

class CartItemRemoved extends CartEvent {
  final String cartItemId;
  const CartItemRemoved(this.cartItemId);
  @override
  List<Object?> get props => [cartItemId];
}

class CartQuantityUpdated extends CartEvent {
  final String cartItemId;
  final int quantity;
  const CartQuantityUpdated(this.cartItemId, this.quantity);
  @override
  List<Object?> get props => [cartItemId, quantity];
}

class CartCleared extends CartEvent {
  const CartCleared();
}

class WishlistToggled extends CartEvent {
  final CartItem item;
  const WishlistToggled(this.item);
  @override
  List<Object?> get props => [item];
}

class CartTabChanged extends CartEvent {
  final int tabIndex; // 0 = cart, 1 = wishlist
  const CartTabChanged(this.tabIndex);
  @override
  List<Object?> get props => [tabIndex];
}
