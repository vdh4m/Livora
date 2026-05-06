// ignore: unused_import
import 'dart:math';
import '../../domain/entities/design_concept.dart';
import '../../domain/entities/design_product.dart';

// ── DesignProduct Model ───────────────────────────────────────────────────────
class DesignProductModel extends DesignProduct {
  const DesignProductModel({
    required super.id,
    required super.name,
    required super.category,
    required super.store,
    required super.price,
    super.currency,
    super.description,
    required super.positionX,
    required super.positionY,
  });

  factory DesignProductModel.fromJson(
      Map<String, dynamic> json, String conceptId, int index) {
    final position = json['position'] as Map<String, dynamic>? ?? {};
    return DesignProductModel(
      id: '${conceptId}_p$index',
      name: json['name'] as String? ?? 'Product',
      category: json['category'] as String? ?? 'Furniture',
      store: json['store'] as String? ?? 'IKEA',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      description: json['description'] as String?,
      positionX: (position['x'] as num?)?.toDouble() ??
          (0.2 + index * 0.15).clamp(0.1, 0.85),
      positionY: (position['y'] as num?)?.toDouble() ??
          (0.5 + (index % 2 == 0 ? 0.1 : -0.1)).clamp(0.1, 0.85),
    );
  }
}

// ── DesignConcept Model ───────────────────────────────────────────────────────
class DesignConceptModel extends DesignConcept {
  const DesignConceptModel({
    required super.id,
    required super.title,
    required super.style,
    required super.description,
    required super.colorPalette,
    required super.products,
    required super.totalPrice,
    super.currency,
    required super.roomType,
  });

  factory DesignConceptModel.fromJson(
      Map<String, dynamic> json, int index, String roomType) {
    final id = json['id'] as String? ?? 'concept_$index';

    // Parse style
    final styleStr = (json['style'] as String? ?? 'modern').toLowerCase();
    final style = DesignStyle.values.firstWhere(
      (s) => s.name.toLowerCase() == styleStr,
      orElse: () => DesignStyle.modern,
    );

    // Parse products
    final rawProducts = json['products'] as List<dynamic>? ?? [];
    final products = rawProducts.asMap().entries.map((e) {
      return DesignProductModel.fromJson(
          e.value as Map<String, dynamic>, id, e.key);
    }).toList();

    // Parse colors
    final rawColors = json['color_palette'] as List<dynamic>?;
    final colors = rawColors?.map((c) => c as String).toList() ??
        ['#F5EDD8', '#2A2520', '#C49A5A'];

    // Total price — sum products if not provided
    final rawTotal = (json['total_price'] as num?)?.toDouble();
    final double totalPrice = rawTotal ??
        products.fold<double>(0.0, (sum, p) => sum + p.price);

    return DesignConceptModel(
      id: id,
      title: json['title'] as String? ?? 'Design ${index + 1}',
      style: style,
      description: json['description'] as String? ?? '',
      colorPalette: colors,
      products: products,
      totalPrice: totalPrice,
      roomType: roomType,
    );
  }
}
