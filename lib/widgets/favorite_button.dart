import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/favorites_provider.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.product, this.small = false});

  final Product product;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.select<FavoritesProvider, bool>(
      (favorites) => favorites.isFavorite(product.id),
    );
    final colors = Theme.of(context).colorScheme;

    return IconButton(
      tooltip: isFavorite ? 'Убрать из избранного' : 'В избранное',
      visualDensity: small ? VisualDensity.compact : VisualDensity.standard,
      style: small
          ? IconButton.styleFrom(backgroundColor: colors.surface.withAlpha(220))
          : null,
      onPressed: () => context.read<FavoritesProvider>().toggle(product),
      icon: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_border,
        color: isFavorite ? Colors.redAccent : null,
        size: small ? 20 : 24,
      ),
    );
  }
}
