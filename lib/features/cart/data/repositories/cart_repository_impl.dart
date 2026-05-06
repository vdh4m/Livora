import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/repositories/cart_repository.dart';
import '../datasources/cart_local_datasource.dart';
import '../models/cart_item_model.dart';

class CartRepositoryImpl implements CartRepository {
  final CartLocalDataSource _local;
  CartRepositoryImpl(this._local);

  // ── Cart ──────────────────────────────────────────────────────────────────
  @override
  Future<Either<Failure, List<CartItem>>> getCartItems() async {
    try {
      return Right(await _local.getCartItems());
    } catch (e) {
      return Left(CacheFailure('Failed to load cart: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> addItem(CartItem item) async {
    try {
      final items = await _local.getCartItems();
      // If same product already in cart → increment quantity
      final idx = items.indexWhere((i) => i.productId == item.productId);
      if (idx != -1) {
        items[idx] = CartItemModel.fromEntity(
            items[idx].copyWith(quantity: items[idx].quantity + 1));
      } else {
        items.add(CartItemModel.fromEntity(item));
      }
      await _local.saveCartItems(items);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to add item: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> removeItem(String cartItemId) async {
    try {
      final items = await _local.getCartItems();
      items.removeWhere((i) => i.id == cartItemId);
      await _local.saveCartItems(items);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to remove item: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> updateQuantity(
      String cartItemId, int qty) async {
    try {
      final items = await _local.getCartItems();
      final idx = items.indexWhere((i) => i.id == cartItemId);
      if (idx != -1) {
        if (qty <= 0) {
          items.removeAt(idx);
        } else {
          items[idx] =
              CartItemModel.fromEntity(items[idx].copyWith(quantity: qty));
        }
        await _local.saveCartItems(items);
      }
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to update quantity: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> clearCart() async {
    try {
      await _local.saveCartItems([]);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to clear cart: $e'));
    }
  }

  // ── Wishlist ──────────────────────────────────────────────────────────────
  @override
  Future<Either<Failure, List<CartItem>>> getWishlistItems() async {
    try {
      return Right(await _local.getWishlistItems());
    } catch (e) {
      return Left(CacheFailure('Failed to load wishlist: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> addToWishlist(CartItem item) async {
    try {
      final items = await _local.getWishlistItems();
      if (!items.any((i) => i.productId == item.productId)) {
        items.add(CartItemModel.fromEntity(
            item.copyWith(isWishlisted: true)));
        await _local.saveWishlistItems(items);
      }
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to add to wishlist: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> removeFromWishlist(String productId) async {
    try {
      final items = await _local.getWishlistItems();
      items.removeWhere((i) => i.productId == productId);
      await _local.saveWishlistItems(items);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to remove from wishlist: $e'));
    }
  }

  @override
  Future<Either<Failure, bool>> isInWishlist(String productId) async {
    try {
      final items = await _local.getWishlistItems();
      return Right(items.any((i) => i.productId == productId));
    } catch (e) {
      return Left(CacheFailure('Failed to check wishlist: $e'));
    }
  }
}
