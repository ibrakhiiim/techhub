class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.category,
    required this.thumbnail,
    required this.images,
    this.brand,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawImages = json['images'];

    return Product(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String? ?? 'Без названия',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num).toDouble(),
      discountPercentage:
          (json['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      category: json['category'] as String? ?? 'other',
      brand: json['brand'] as String?,
      thumbnail: json['thumbnail'] as String? ?? '',
      images: rawImages is List
          ? rawImages.whereType<String>().toList()
          : const <String>[],
    );
  }

  final int id;
  final String title;
  final String description;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final String category;
  final String? brand;
  final String thumbnail;
  final List<String> images;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'price': price,
        'discountPercentage': discountPercentage,
        'rating': rating,
        'stock': stock,
        'category': category,
        'brand': brand,
        'thumbnail': thumbnail,
        'images': images,
      };

  List<String> get gallery => images.isNotEmpty ? images : [thumbnail];

  bool get inStock => stock > 0;

  bool get hasDiscount => discountPercentage >= 1;

  double get oldPrice =>
      hasDiscount ? price / (1 - discountPercentage / 100) : price;
}
