import 'package:flutter_test/flutter_test.dart';
import 'package:techhub/utils/formatters.dart';

void main() {
  test('formatPrice adds a thousands separator', () {
    expect(formatPrice(1299.5), '\$1 299.50');
  });

  test('categoryLabel translates API slugs', () {
    expect(categoryLabel('laptops'), 'Ноутбуки');
  });
}
