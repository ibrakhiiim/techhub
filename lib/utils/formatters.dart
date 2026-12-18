String formatPrice(double value) {
  final parts = value.toStringAsFixed(2).split('.');
  final integerPart = parts[0];
  final buffer = StringBuffer();

  for (var i = 0; i < integerPart.length; i++) {
    final digitsLeft = integerPart.length - i;
    buffer.write(integerPart[i]);
    if (digitsLeft > 1 && digitsLeft % 3 == 1) buffer.write(' ');
  }
  return '\$$buffer.${parts[1]}';
}

String categoryLabel(String slug) => switch (slug) {
      'all' => 'Все',
      'smartphones' => 'Смартфоны',
      'laptops' => 'Ноутбуки',
      'tablets' => 'Планшеты',
      'mobile-accessories' => 'Аксессуары',
      _ => slug,
    };

String productsCountLabel(int count) {
  final mod10 = count % 10;
  final mod100 = count % 100;
  if (mod10 == 1 && mod100 != 11) return '$count товар';
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
    return '$count товара';
  }
  return '$count товаров';
}

String badgeText(int count) => count > 99 ? '99+' : '$count';
