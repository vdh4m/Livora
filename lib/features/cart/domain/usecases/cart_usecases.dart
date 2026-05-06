import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/cart_item.dart';
import '../repositories/cart_repository.dart';

class GetCartItemsUseCase {
  final CartRepository _repo;
  const GetCartItemsUseCase(this._repo);
  Future<Either<Failure, List<CartItem>>> call() => _repo.getCartItems();
}

class AddToCartUseCase {
  final CartRepository _repo;
  const AddToCartUseCase(this._repo);
  Future<Either<Failure, void>> call(CartItem item) => _repo.addItem(item);
}

class RemoveFromCartUseCase {
  final CartRepository _repo;
  const RemoveFromCartUseCase(this._repo);
  Future<Either<Failure, void>> call(String cartItemId) =>
      _repo.removeItem(cartItemId);
}

class UpdateQuantityUseCase {
  final CartRepository _repo;
  const UpdateQuantityUseCase(this._repo);
  Future<Either<Failure, void>> call(String cartItemId, int qty) =>
      _repo.updateQuantity(cartItemId, qty);
}

class ClearCartUseCase {
  final CartRepository _repo;
  const ClearCartUseCase(this._repo);
  Future<Either<Failure, void>> call() => _repo.clearCart();
}

class GetWishlistUseCase {
  final CartRepository _repo;
  const GetWishlistUseCase(this._repo);
  Future<Either<Failure, List<CartItem>>> call() =>
      _repo.getWishlistItems();
}

class ToggleWishlistUseCase {
  final CartRepository _repo;
  const ToggleWishlistUseCase(this._repo);

  Future<Either<Failure, void>> call(CartItem item) async {
    final isInResult = await _repo.isInWishlist(item.productId);
    return isInResult.fold(
      (f) => Left(f),
      (isIn) => isIn
          ? _repo.removeFromWishlist(item.productId)
          : _repo.addToWishlist(item),
    );
  }
}
