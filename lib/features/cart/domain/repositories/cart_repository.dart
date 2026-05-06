import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/cart_item.dart';

abstract class CartRepository {
  Future<Either<Failure, List<CartItem>>> getCartItems();
  Future<Either<Failure, void>> addItem(CartItem item);
  Future<Either<Failure, void>> removeItem(String cartItemId);
  Future<Either<Failure, void>> updateQuantity(String cartItemId, int qty);
  Future<Either<Failure, void>> clearCart();

  Future<Either<Failure, List<CartItem>>> getWishlistItems();
  Future<Either<Failure, void>> addToWishlist(CartItem item);
  Future<Either<Failure, void>> removeFromWishlist(String productId);
  Future<Either<Failure, bool>> isInWishlist(String productId);
}
