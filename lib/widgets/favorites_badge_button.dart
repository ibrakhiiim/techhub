import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/favorites_provider.dart';
import '../utils/formatters.dart';

class FavoritesBadgeButton extends StatelessWidget {
  const FavoritesBadgeButton({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<FavoritesProvider>().count;

    return IconButton(
      tooltip: 'Избранное',
      onPressed: () => context.push('/favorites'),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text(badgeText(count)),
        child: const Icon(Icons.favorite_border),
      ),
    );
  }
}
