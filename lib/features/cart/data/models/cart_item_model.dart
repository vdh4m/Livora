import '../../domain/entities/cart_item.dart';

class CartItemModel extends CartItem {
  const CartItemModel({
    required super.id,
    required super.productId,
    required super.name,
    required super.category,
    required super.store,
    required super.price,
    super.currency,
    super.quantity,
    super.isWishlisted,
    super.imageUrl,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) => CartItemModel(
        id: json['id'] as String,
        productId: json['product_id'] as String,
        name: json['name'] as String,
        category: json['category'] as String,
        store: json['store'] as String,
        price: (json['price'] as num).toDouble(),
        currency: json['currency'] as String? ?? 'EGP',
        quantity: json['quantity'] as int? ?? 1,
        isWishlisted: json['is_wishlisted'] as bool? ?? false,
        imageUrl: json['image_url'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'product_id': productId,
        'name': name,
        'category': category,
        'store': store,
        'price': price,
        'currency': currency,
        'quantity': quantity,
        'is_wishlisted': isWishlisted,
        'image_url': imageUrl,
      };

  factory CartItemModel.fromEntity(CartItem item) => CartItemModel(
        id: item.id,
        productId: item.productId,
        name: item.name,
        category: item.category,
        store: item.store,
        price: item.price,
        currency: item.currency,
        quantity: item.quantity,
        isWishlisted: item.isWishlisted,
        imageUrl: item.imageUrl,
      );
}
