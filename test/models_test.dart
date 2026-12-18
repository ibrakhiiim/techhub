import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub/models/product.dart';
import 'package:techhub/providers/cart_provider.dart';
import 'package:techhub/services/storage_service.dart';

Map<String, dynamic> _productJson({Object price = 199}) => {
      'id': 1,
      'title': 'iPhone',
      'price': price,
      'category': 'smartphones',
      'thumbnail': 'thumb.webp',
      'images': ['1.webp', '2.webp'],
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Product.fromJson', () {
    test('int price is safely converted to double', () {
      final product = Product.fromJson(_productJson(price: 199));
      expect(product.price, isA<double>());
      expect(product.price, 199.0);
    });

    test('missing optional fields fall back to defaults', () {
      final product = Product.fromJson({'id': 2, 'price': 10.5});
      expect(product.title, 'Без названия');
      expect(product.brand, isNull);
      expect(product.images, isEmpty);
      expect(product.stock, 0);
    });

    test('toJson → fromJson keeps the data', () {
      final original = Product.fromJson(_productJson(price: 99.99));
      final copy = Product.fromJson(original.toJson());
      expect(copy.id, original.id);
      expect(copy.price, original.price);
      expect(copy.images, original.images);
    });
  });

  group('CartProvider', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('adding the same product twice increases quantity', () async {
      final cart = CartProvider(await StorageService.create());
      final product = Product.fromJson(_productJson());

      cart.add(product);
      cart.add(product);

      expect(cart.items.length, 1);
      expect(cart.totalCount, 2);
      expect(cart.totalPrice, 398.0);
    });

    test('cart is restored after "restart"', () async {
      CartProvider(await StorageService.create())
          .add(Product.fromJson(_productJson()));
      await Future<void>.delayed(Duration.zero);

      final restored = CartProvider(await StorageService.create());
      expect(restored.totalCount, 1);
    });
  });
}
