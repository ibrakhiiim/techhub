import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/products_provider.dart';
import '../utils/formatters.dart';

IconData _categoryIcon(String slug) => switch (slug) {
      'smartphones' => Icons.smartphone,
      'laptops' => Icons.laptop_mac,
      'tablets' => Icons.tablet_mac,
      'mobile-accessories' => Icons.headphones,
      _ => Icons.apps,
    };

class CategoryChips extends StatelessWidget {
  const CategoryChips({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductsProvider>();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          for (final category in provider.categories)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                avatar: Icon(_categoryIcon(category), size: 18),
                showCheckmark: false,
                label: Text(categoryLabel(category)),
                selected: category == provider.selectedCategory,
                onSelected: (_) =>
                    context.read<ProductsProvider>().selectCategory(category),
              ),
            ),
        ],
      ),
    );
  }
}
