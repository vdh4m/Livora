import 'package:equatable/equatable.dart';

class CartItem extends Equatable {
  final String id;          // unique cart entry id
  final String productId;
  final String name;
  final String category;
  final String store;
  final double price;
  final String currency;
  final int quantity;
  final bool isWishlisted;
  final String? imageUrl;

  const CartItem({
    required this.id,
    required this.productId,
    required this.name,
    required this.category,
    required this.store,
    required this.price,
    this.currency = 'EGP',
    this.quantity = 1,
    this.isWishlisted = false,
    this.imageUrl,
  });

  double get totalPrice => price * quantity;

  String get formattedPrice {
    final f = price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return '$f $currency';
  }

  String get formattedTotal {
    final f = totalPrice.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return '$f $currency';
  }

  CartItem copyWith({
    String? id,
    String? productId,
    String? name,
    String? category,
    String? store,
    double? price,
    String? currency,
    int? quantity,
    bool? isWishlisted,
    String? imageUrl,
  }) {
    return CartItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      name: name ?? this.name,
      category: category ?? this.category,
      store: store ?? this.store,
      price: price ?? this.price,
      currency: currency ?? this.currency,
      quantity: quantity ?? this.quantity,
      isWishlisted: isWishlisted ?? this.isWishlisted,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  @override
  List<Object?> get props =>
      [id, productId, name, price, quantity, isWishlisted];
}
