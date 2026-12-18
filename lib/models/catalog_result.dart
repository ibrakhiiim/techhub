import 'product.dart';

class CatalogResult {
  const CatalogResult({
    required this.products,
    this.failedCategories = const [],
  });

  final List<Product> products;
  final List<String> failedCategories;

  bool get isPartial => failedCategories.isNotEmpty;
}
