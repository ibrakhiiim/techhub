import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/storage_service.dart';

class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider(StorageService storage)
      : _storage = storage,
        _items = {
          for (final product in storage.loadFavorites()) product.id: product,
        };

  final StorageService _storage;
  Map<int, Product> _items;

  List<Product> get items => List.unmodifiable(_items.values);

  int get count => _items.length;

  bool isFavorite(int productId) => _items.containsKey(productId);

  void toggle(Product product) {
    _items = isFavorite(product.id)
        ? (Map.of(_items)..remove(product.id))
        : {..._items, product.id: product};
    notifyListeners();
    unawaited(_storage.saveFavorites(_items.values.toList()));
  }
}
