import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

class StorageService {
  StorageService._(this._prefs);

  final SharedPreferences _prefs;

  static const String _themeKey = 'is_dark_mode';
  static const String _cartKey = 'cart_items';
  static const String _favoritesKey = 'favorite_products';

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService._(prefs);
  }

  bool loadIsDark() => _prefs.getBool(_themeKey) ?? false;

  Future<void> saveIsDark(bool isDark) async {
    await _prefs.setBool(_themeKey, isDark);
  }

  List<CartItem> loadCart() =>
      _decodeList(_prefs.getString(_cartKey), CartItem.fromJson);

  Future<void> saveCart(List<CartItem> items) async {
    final json = jsonEncode(items.map((item) => item.toJson()).toList());
    await _prefs.setString(_cartKey, json);
  }

  List<Product> loadFavorites() =>
      _decodeList(_prefs.getString(_favoritesKey), Product.fromJson);

  Future<void> saveFavorites(List<Product> products) async {
    final json = jsonEncode(products.map((p) => p.toJson()).toList());
    await _prefs.setString(_favoritesKey, json);
  }

  List<T> _decodeList<T>(
    String? raw,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    if (raw == null) return [];
    final decoded = _tryDecodeList(raw);
    if (decoded == null) return [];

    final result = <T>[];
    for (final item in decoded) {
      try {
        result.add(fromJson(item as Map<String, dynamic>));
      } catch (_) {
        continue;
      }
    }
    return result;
  }

  List<dynamic>? _tryDecodeList(String raw) {
    try {
      return jsonDecode(raw) as List<dynamic>;
    } catch (_) {
      return null;
    }
  }
}
