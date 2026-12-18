import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/catalog_result.dart';
import '../models/product.dart';
import '../models/sort_option.dart';
import '../services/api_service.dart';
import '../utils/error_messages.dart';

enum LoadStatus { loading, success, error }

class ProductsProvider extends ChangeNotifier {
  ProductsProvider(this._api);

  final ApiService _api;

  static const String allCategories = 'all';
  static const Duration _debounceDelay = Duration(milliseconds: 400);

  LoadStatus _status = LoadStatus.loading;
  List<Product> _products = [];
  List<String> _failedCategories = [];
  String? _errorMessage;
  String _selectedCategory = allCategories;
  String _query = '';
  SortOption _sort = SortOption.popular;
  Timer? _debounce;

  LoadStatus get status => _status;
  String? get errorMessage => _errorMessage;
  String get selectedCategory => _selectedCategory;
  String get query => _query;
  SortOption get sort => _sort;

  List<String> get failedCategories => List.unmodifiable(_failedCategories);

  List<String> get categories =>
      const [allCategories, ...ApiService.techCategories];

  List<Product> get visibleProducts {
    final q = _query.toLowerCase();
    final result = _products.where((product) {
      final matchesCategory = _selectedCategory == allCategories ||
          product.category == _selectedCategory;
      final matchesQuery = q.isEmpty ||
          product.title.toLowerCase().contains(q) ||
          (product.brand?.toLowerCase().contains(q) ?? false);
      return matchesCategory && matchesQuery;
    }).toList();

    switch (_sort) {
      case SortOption.popular:
        break;
      case SortOption.priceLow:
        result.sort((a, b) => a.price.compareTo(b.price));
      case SortOption.priceHigh:
        result.sort((a, b) => b.price.compareTo(a.price));
      case SortOption.rating:
        result.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return result;
  }

  void setSort(SortOption sort) {
    if (sort == _sort) return;
    _sort = sort;
    notifyListeners();
  }

  Future<void> loadProducts() async {
    _status = LoadStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _apply(await _api.fetchTechProducts());
    } catch (e) {
      _errorMessage = describeError(e);
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  Future<String?> refresh() async {
    if (_status == LoadStatus.loading) return null;

    try {
      _apply(await _api.fetchTechProducts());
      notifyListeners();
      return null;
    } catch (e) {
      final message = describeError(e);
      if (_products.isNotEmpty) return message;

      _errorMessage = message;
      _status = LoadStatus.error;
      notifyListeners();
      return null;
    }
  }

  void _apply(CatalogResult result) {
    _products = result.products;
    _failedCategories = result.failedCategories;
    _status = LoadStatus.success;
    _errorMessage = null;
  }

  void selectCategory(String category) {
    if (category == _selectedCategory) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(_debounceDelay, () {
      _query = value.trim();
      notifyListeners();
    });
  }

  void clearSearch() {
    _debounce?.cancel();
    _query = '';
    notifyListeners();
  }

  Product? findById(int id) {
    for (final product in _products) {
      if (product.id == id) return product;
    }
    return null;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
