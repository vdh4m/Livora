import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final String id;
  final String name;
  final String category;
  final double price;
  final String currency;
  final String store;
  final String imageUrl;
  final double? rating;
  final int? reviewCount;
  final bool isAvailable;
  final String? arModelUrl;
  final List<String> colors;
  final String? description;
  final String? productUrl;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    this.currency = 'EGP',
    required this.store,
    required this.imageUrl,
    this.rating,
    this.reviewCount,
    this.isAvailable = true,
    this.arModelUrl,
    this.colors = const [],
    this.description,
    this.productUrl,
  });

  String get formattedPrice {
    final formatted = price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return '$formatted $currency';
  }

  @override
  List<Object?> get props => [
        id, name, category, price, currency,
        store, imageUrl, rating, reviewCount,
        isAvailable, arModelUrl, colors, description, productUrl,
      ];
}
