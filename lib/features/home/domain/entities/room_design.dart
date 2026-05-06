import 'package:equatable/equatable.dart';

class RoomDesign extends Equatable {
  final String id;
  final String title;
  final String style;
  final String imageUrl;
  final List<String> productIds;
  final double totalPrice;
  final String currency;

  const RoomDesign({
    required this.id,
    required this.title,
    required this.style,
    required this.imageUrl,
    required this.productIds,
    required this.totalPrice,
    this.currency = 'EGP',
  });

  String get formattedPrice {
    final f = totalPrice.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return '$f $currency';
  }

  @override
  List<Object?> get props =>
      [id, title, style, imageUrl, productIds, totalPrice, currency];
}
