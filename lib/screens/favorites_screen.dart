import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/favorites_provider.dart';
import '../widgets/cart_badge_button.dart';
import '../widgets/product_card.dart';
import '../widgets/status_views.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>().items;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Избранное'),
        actions: const [CartBadgeButton()],
      ),
      body: favorites.isEmpty
          ? ScrollableCenter(
              child: EmptyView(
                icon: Icons.favorite_border,
                title: 'Пока пусто',
                subtitle: 'Нажмите ♡ на товаре, чтобы сохранить его здесь',
                actionLabel: 'В каталог',
                onAction: () => context.go('/'),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: productGridDelegate,
              itemCount: favorites.length,
              itemBuilder: (context, index) =>
                  ProductCard(product: favorites[index]),
            ),
    );
  }
}
