import 'package:dio/dio.dart';
import '../models/home_models.dart';

abstract class HomeRemoteDataSource {
  Future<List<ProductModel>> getTrendingProducts({String? category});
  Future<List<RoomDesignModel>> getFeaturedRooms();
  Future<List<ProductModel>> searchProducts({
    required String query,
    String? category,
    double? maxPrice,
    String? style,
  });
  Future<List<String>> getCategories();
}

/// Live implementation — fetches IKEA products from JSONBin API.
class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  final Dio _dio;

  const HomeRemoteDataSourceImpl(this._dio);

  static const String _apiUrl =
      'https://api.jsonbin.io/v3/b/69f6fb6c36566621a81c6910';

  // Cache so we only hit the network once per app session
  static List<ProductModel>? _cachedProducts;

  Future<List<ProductModel>> _fetchAllProducts() async {
    if (_cachedProducts != null) return _cachedProducts!;

    try {
      final response = await _dio.get<Map<String, dynamic>>(_apiUrl);
      final record = response.data?['record'] as Map<String, dynamic>?;
      final data = record?['data'] as List<dynamic>?;
      if (data == null) throw Exception('Invalid API response format');

      final rawProducts = data
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList();

      // Deduplicate products by id to avoid wishlist/cart confusion
      final uniqueProducts = <String, ProductModel>{};
      for (final p in rawProducts) {
        if (!uniqueProducts.containsKey(p.id)) {
          uniqueProducts[p.id] = p;
        }
      }
      _cachedProducts = uniqueProducts.values.toList();
      return _cachedProducts!;
    } catch (e) {
      // Fallback to mock data if network fails
      _cachedProducts = _fallbackProducts;
      return _cachedProducts!;
    }
  }

  @override
  Future<List<ProductModel>> getTrendingProducts({String? category}) async {
    final all = await _fetchAllProducts();
    if (category == null || category == 'All') return all;
    return all.where((p) => p.category == category).toList();
  }

  @override
  Future<List<RoomDesignModel>> getFeaturedRooms() async {
    // Use first few products to build featured room collections
    final all = await _fetchAllProducts();
    if (all.length < 6) return _staticRooms;

    return [
      RoomDesignModel(
        id: 'r1',
        title: 'Modern Living',
        style: 'Modern',
        imageUrl: '',
        productIds: all.take(3).map((p) => p.id).toList(),
        totalPrice: all.take(3).fold(0.0, (s, p) => s + p.price),
      ),
      RoomDesignModel(
        id: 'r2',
        title: 'Warm Scandinavian',
        style: 'Scandinavian',
        imageUrl: '',
        productIds: all.skip(3).take(3).map((p) => p.id).toList(),
        totalPrice: all.skip(3).take(3).fold(0.0, (s, p) => s + p.price),
      ),
      RoomDesignModel(
        id: 'r3',
        title: 'Bohemian Lounge',
        style: 'Bohemian',
        imageUrl: '',
        productIds: all.skip(6).take(3).map((p) => p.id).toList(),
        totalPrice: all.skip(6).take(3).fold(0.0, (s, p) => s + p.price),
      ),
    ];
  }

  @override
  Future<List<ProductModel>> searchProducts({
    required String query,
    String? category,
    double? maxPrice,
    String? style,
  }) async {
    final all = await _fetchAllProducts();
    return all.where((p) {
      final matchesQuery = query.isEmpty ||
          p.name.toLowerCase().contains(query.toLowerCase()) ||
          p.category.toLowerCase().contains(query.toLowerCase()) ||
          p.store.toLowerCase().contains(query.toLowerCase());
      final matchesCategory =
          category == null || category == 'All' || p.category == category;
      final matchesPrice = maxPrice == null || p.price <= maxPrice;
      return matchesQuery && matchesCategory && matchesPrice;
    }).toList();
  }

  @override
  Future<List<String>> getCategories() async {
    final all = await _fetchAllProducts();
    final cats = all.map((p) => p.category).toSet().toList()..sort();
    return ['All', ...cats];
  }

  // ── Fallback static rooms (used when products are < 6) ─────────────────────
  static const List<RoomDesignModel> _staticRooms = [
    RoomDesignModel(
      id: 'r1',
      title: 'Modern Living',
      style: 'Modern',
      imageUrl: '',
      productIds: [],
      totalPrice: 52000,
    ),
    RoomDesignModel(
      id: 'r2',
      title: 'Warm Scandinavian',
      style: 'Scandinavian',
      imageUrl: '',
      productIds: [],
      totalPrice: 28000,
    ),
    RoomDesignModel(
      id: 'r3',
      title: 'Bohemian Lounge',
      style: 'Bohemian',
      imageUrl: '',
      productIds: [],
      totalPrice: 33000,
    ),
  ];

  // ── Fallback products if network is unavailable ─────────────────────────────
  static final List<ProductModel> _fallbackProducts = [
    const ProductModel(
      id: 'p1',
      name: 'SÖDERHAMN Corner Sofa',
      category: 'Furniture',
      price: 24999,
      store: 'IKEA',
      imageUrl: '',
      rating: 4.7,
      reviewCount: 312,
      colors: ['#8B7355', '#2C2C2C', '#F5F5F0'],
      description: 'A generous corner sofa with soft, deep seats.',
    ),
    const ProductModel(
      id: 'p2',
      name: 'KALLAX Shelf Unit',
      category: 'Furniture',
      price: 5499,
      store: 'IKEA',
      imageUrl: '',
      rating: 4.5,
      reviewCount: 890,
      colors: ['#FFFFFF', '#000000', '#5F3B1D'],
    ),
    const ProductModel(
      id: 'p3',
      name: 'LACK TV Bench',
      category: 'Furniture',
      price: 3995,
      store: 'IKEA',
      imageUrl: '',
      rating: 4.7,
      reviewCount: 146,
      colors: ['#FFFFFF'],
    ),
  ];
}
