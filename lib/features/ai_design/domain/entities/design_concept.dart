import 'package:equatable/equatable.dart';
import 'design_product.dart';

enum DesignStyle { modern, scandinavian, bohemian, classic, industrial }

extension DesignStyleExt on DesignStyle {
  String get label {
    switch (this) {
      case DesignStyle.modern:       return 'Modern';
      case DesignStyle.scandinavian: return 'Scandinavian';
      case DesignStyle.bohemian:     return 'Bohemian';
      case DesignStyle.classic:      return 'Classic';
      case DesignStyle.industrial:   return 'Industrial';
    }
  }

  String get emoji {
    switch (this) {
      case DesignStyle.modern:       return '◼';
      case DesignStyle.scandinavian: return '◈';
      case DesignStyle.bohemian:     return '◎';
      case DesignStyle.classic:      return '◇';
      case DesignStyle.industrial:   return '▣';
    }
  }
}

class DesignConcept extends Equatable {
  final String id;
  final String title;
  final DesignStyle style;
  final String description;
  final List<String> colorPalette;  // hex strings
  final List<DesignProduct> products;
  final double totalPrice;
  final String currency;
  final String roomType;

  const DesignConcept({
    required this.id,
    required this.title,
    required this.style,
    required this.description,
    required this.colorPalette,
    required this.products,
    required this.totalPrice,
    this.currency = 'EGP',
    required this.roomType,
  });

  String get formattedTotal {
    final f = totalPrice.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return '$f $currency';
  }

  @override
  List<Object?> get props =>
      [id, title, style, description, products, totalPrice];
}
