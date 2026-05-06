import '../../domain/entities/product.dart';
import '../../domain/entities/room_design.dart';

// ── Product Model ─────────────────────────────────────────────────────────────
class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.name,
    required super.category,
    required super.price,
    super.currency,
    required super.store,
    required super.imageUrl,
    super.rating,
    super.reviewCount,
    super.isAvailable,
    super.arModelUrl,
    super.colors,
    super.description,
    super.productUrl,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
        id: json['id'] as String,
        name: _cleanName(json['name'] as String? ?? ''),
        category: json['category'] as String? ?? 'Furniture',
        price: (json['price'] as num).toDouble(),
        currency: json['currency'] as String? ?? 'EGP',
        store: json['store'] as String? ?? 'IKEA',
        // API uses camelCase 'imageUrl'
        imageUrl: (json['imageUrl'] ?? json['image_url'] ?? '') as String,
        rating: (json['rating'] as num?)?.toDouble(),
        reviewCount: json['reviewCount'] as int? ?? json['review_count'] as int?,
        isAvailable: json['is_available'] as bool? ?? true,
        arModelUrl: json['ar_model_url'] as String?,
        colors: (json['colors'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            [],
        description: json['description'] as String?,
        productUrl: json['productUrl'] as String? ?? json['product_url'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'price': price,
        'currency': currency,
        'store': store,
        'imageUrl': imageUrl,
        'rating': rating,
        'reviewCount': reviewCount,
        'is_available': isAvailable,
        'ar_model_url': arModelUrl,
        'colors': colors,
        'description': description,
        'productUrl': productUrl,
      };

  /// Clean up doubled IKEA product names like "BILLY\nBookcase, white BILLY\nBookcase, white"
  static String _cleanName(String raw) {
    final parts = raw.split('\n');
    if (parts.length >= 2) {
      return '${parts[0].trim()} ${parts[1].split(parts[0].trim()).first.trim()}';
    }
    return raw.trim();
  }
}

// ── Room Design Model ─────────────────────────────────────────────────────────
class RoomDesignModel extends RoomDesign {
  const RoomDesignModel({
    required super.id,
    required super.title,
    required super.style,
    required super.imageUrl,
    required super.productIds,
    required super.totalPrice,
    super.currency,
  });

  factory RoomDesignModel.fromJson(Map<String, dynamic> json) =>
      RoomDesignModel(
        id: json['id'] as String,
        title: json['title'] as String,
        style: json['style'] as String,
        imageUrl: json['image_url'] as String,
        productIds: (json['product_ids'] as List<dynamic>)
            .map((e) => e as String)
            .toList(),
        totalPrice: (json['total_price'] as num).toDouble(),
        currency: json['currency'] as String? ?? 'EGP',
      );
}
