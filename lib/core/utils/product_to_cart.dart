import '../../features/cart/domain/entities/cart_item.dart';
import '../../features/home/domain/entities/product.dart';

/// Converts a catalog Product to a CartItem
CartItem productToCartItem(Product product) {
  return CartItem(
    id: 'cart_${product.id}_${DateTime.now().millisecondsSinceEpoch}',
    productId: product.id,
    name: product.name,
    category: product.category,
    store: product.store,
    price: product.price,
    currency: product.currency,
  );
}
