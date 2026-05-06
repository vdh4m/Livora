import 'package:equatable/equatable.dart';

class DesignProduct extends Equatable {
  final String id;
  final String name;
  final String category;
  final String store;
  final double price;
  final String currency;
  final String? description;
  // Relative position on the room image (0.0–1.0)
  final double positionX;
  final double positionY;

  const DesignProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.store,
    required this.price,
    this.currency = 'EGP',
    this.description,
    required this.positionX,
    required this.positionY,
  });

  String get formattedPrice {
    final f = price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return '$f $currency';
  }

  @override
  List<Object?> get props =>
      [id, name, category, store, price, positionX, positionY];
}
