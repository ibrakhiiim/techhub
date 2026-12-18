import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../utils/error_messages.dart';

enum LoadStatus { loading, success, error }

class ProductsProvider extends ChangeNotifier {
  ProductsProvider(this._api);

  final ApiService _api;

  static const String allCategories = 'all';

  LoadStatus _status = LoadStatus.loading;
  List<Product> _products = [];
  String? _errorMessage;
  String _selectedCategory = allCategories;

  LoadStatus get status => _status;
  String? get errorMessage => _errorMessage;
  String get selectedCategory => _selectedCategory;

  List<String> get categories =>
      const [allCategories, ...ApiService.techCategories];

  List<Product> get visibleProducts {
    if (_selectedCategory == allCategories) return List.unmodifiable(_products);
    return _products
        .where((product) => product.category == _selectedCategory)
        .toList();
  }

  Future<void> loadProducts() async {
    _status = LoadStatus.loading;
    _errorMessage = null;
    notifyListeners();
    await _fetch();
  }

  Future<void> refresh() async {
    if (_status == LoadStatus.loading) return;
    await _fetch();
  }

  Future<void> _fetch() async {
    try {
      _products = await _api.fetchTechProducts();
      _status = LoadStatus.success;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = describeError(e);
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  void selectCategory(String category) {
    if (category == _selectedCategory) return;
    _selectedCategory = category;
    notifyListeners();
  }

  Product? findById(int id) {
    for (final product in _products) {
      if (product.id == id) return product;
    }
    return null;
  }
}
