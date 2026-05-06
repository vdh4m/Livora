import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item_model.dart';

abstract class CartLocalDataSource {
  Future<List<CartItemModel>> getCartItems();
  Future<void> saveCartItems(List<CartItemModel> items);
  Future<List<CartItemModel>> getWishlistItems();
  Future<void> saveWishlistItems(List<CartItemModel> items);
}

class CartLocalDataSourceImpl implements CartLocalDataSource {
  final SharedPreferences _prefs;
  static const _cartKey = 'livora_cart';
  static const _wishlistKey = 'livora_wishlist';

  CartLocalDataSourceImpl(this._prefs);

  @override
  Future<List<CartItemModel>> getCartItems() async {
    final json = _prefs.getString(_cartKey);
    if (json == null) return [];
    final list = jsonDecode(json) as List<dynamic>;
    return list
        .map((e) => CartItemModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> saveCartItems(List<CartItemModel> items) async {
    final json = jsonEncode(items.map((e) => e.toJson()).toList());
    await _prefs.setString(_cartKey, json);
  }

  @override
  Future<List<CartItemModel>> getWishlistItems() async {
    final json = _prefs.getString(_wishlistKey);
    if (json == null) return [];
    final list = jsonDecode(json) as List<dynamic>;
    return list
        .map((e) => CartItemModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> saveWishlistItems(List<CartItemModel> items) async {
    final json = jsonEncode(items.map((e) => e.toJson()).toList());
    await _prefs.setString(_wishlistKey, json);
  }
}
