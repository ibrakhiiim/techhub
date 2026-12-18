import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/storage_service.dart';

class CartProvider extends ChangeNotifier {
  CartProvider(StorageService storage)
      : _storage = storage,
        _items = {
          for (final item in storage.loadCart()) item.product.id: item,
        };

  final StorageService _storage;

  Map<int, CartItem> _items;

  List<CartItem> get items => List.unmodifiable(_items.values);

  bool get isEmpty => _items.isEmpty;

  int get totalCount =>
      _items.values.fold<int>(0, (sum, item) => sum + item.quantity);

  double get totalPrice =>
      _items.values.fold<double>(0, (sum, item) => sum + item.totalPrice);

  int quantityOf(int productId) => _items[productId]?.quantity ?? 0;

  void add(Product product) {
    final existing = _items[product.id];
    final updated = existing == null
        ? CartItem(product: product)
        : existing.copyWith(quantity: existing.quantity + 1);
    _update({..._items, product.id: updated});
  }

  void decrement(int productId) {
    final existing = _items[productId];
    if (existing == null) return;

    if (existing.quantity <= 1) {
      remove(productId);
      return;
    }
    _update({
      ..._items,
      productId: existing.copyWith(quantity: existing.quantity - 1),
    });
  }

  void remove(int productId) {
    if (!_items.containsKey(productId)) return;
    _update(Map.of(_items)..remove(productId));
  }

  void restore(CartItem item, {int? index}) {
    final items = _items.values.toList();
    final position = (index ?? items.length).clamp(0, items.length).toInt();
    items.insert(position, item);
    _update({for (final entry in items) entry.product.id: entry});
  }

  void clear() {
    if (_items.isEmpty) return;
    _update({});
  }

  void _update(Map<int, CartItem> newItems) {
    _items = newItems;
    notifyListeners();
    unawaited(_storage.saveCart(newItems.values.toList()));
  }
}
