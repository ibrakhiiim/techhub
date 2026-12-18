import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/catalog_result.dart';
import '../models/product.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  bool get isNotFound => statusCode == 404;

  @override
  String toString() => message;
}

class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String baseUrl = 'https://dummyjson.com';
  static const Duration _timeout = Duration(seconds: 12);

  static const List<String> techCategories = [
    'smartphones',
    'laptops',
    'tablets',
    'mobile-accessories',
  ];

  Future<CatalogResult> fetchTechProducts() async {
    final results = await Future.wait(techCategories.map(_fetchCategorySafely));

    final products = <Product>[];
    final failed = <String>[];
    Object? firstError;

    for (var i = 0; i < results.length; i++) {
      final error = results[i].error;
      if (error == null) {
        products.addAll(results[i].products);
      } else {
        failed.add(techCategories[i]);
        firstError ??= error;
      }
    }

    if (products.isEmpty && firstError != null) throw firstError;
    return CatalogResult(products: products, failedCategories: failed);
  }

  Future<({List<Product> products, Object? error})> _fetchCategorySafely(
    String category,
  ) async {
    try {
      return (products: await fetchByCategory(category), error: null);
    } catch (e) {
      return (products: const <Product>[], error: e);
    }
  }

  Future<List<Product>> fetchByCategory(String category) async {
    final data = await _getJson('/products/category/$category');
    final rawList = data['products'] as List<dynamic>? ?? const [];

    final products = <Product>[];
    for (final item in rawList) {
      try {
        products.add(Product.fromJson(item as Map<String, dynamic>));
      } catch (e) {
        debugPrint('TechHub: пропущен битый товар — $e');
      }
    }
    return products;
  }

  Future<Product> fetchProductById(int id) async {
    final data = await _getJson('/products/$id');
    return Product.fromJson(data);
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(_timeout);
    } on SocketException {
      throw const ApiException(
        'Нет подключения к интернету. Проверьте Wi-Fi или мобильные данные.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Нет подключения к интернету. Проверьте Wi-Fi или мобильные данные.',
      );
    } on TimeoutException {
      throw const ApiException('Сервер не отвечает. Попробуйте ещё раз.');
    }
  }

  Future<Map<String, dynamic>> _getJson(String path) async {
    final response = await _send(() => _client.get(Uri.parse('$baseUrl$path')));
    return _decode(response);
  }

  Map<String, dynamic> _decode(http.Response response) {
    if (response.statusCode == 404) {
      throw const ApiException('Товар не найден (404)', statusCode: 404);
    }
    if (response.statusCode != 200) {
      throw ApiException(
        'Ошибка сервера: ${response.statusCode}',
        statusCode: response.statusCode,
      );
    }
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }
}
