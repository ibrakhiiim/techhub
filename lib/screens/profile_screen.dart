import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/theme_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final cartCount = context.watch<CartProvider>().totalCount;
    final favoritesCount = context.watch<FavoritesProvider>().count;

    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Тёмная тема'),
                  subtitle: const Text('Сохраняется после перезапуска'),
                  value: isDark,
                  onChanged: (_) => context.read<ThemeProvider>().toggleTheme(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.shopping_cart_outlined),
                  title: const Text('В корзине'),
                  trailing: Text('$cartCount шт.'),
                  onTap: () => context.push('/cart'),
                ),
                ListTile(
                  leading: const Icon(Icons.favorite_border),
                  title: const Text('В избранном'),
                  trailing: Text('$favoritesCount'),
                  onTap: () => context.push('/favorites'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
