import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/products_provider.dart';
import '../widgets/cart_badge_button.dart';
import '../widgets/category_chips.dart';
import '../widgets/favorites_badge_button.dart';
import '../widgets/product_card.dart';
import '../widgets/search_field.dart';
import '../widgets/status_views.dart';
import '../widgets/theme_toggle_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'TechHub',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          const ThemeToggleButton(),
          const FavoritesBadgeButton(),
          const CartBadgeButton(),
          IconButton(
            tooltip: 'Профиль',
            onPressed: () => context.push('/profile'),
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),
      body: const SafeArea(child: _CatalogBody()),
    );
  }
}

class _CatalogBody extends StatelessWidget {
  const _CatalogBody();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductsProvider>();
    final products = provider.visibleProducts;

    return RefreshIndicator(
      onRefresh: () => context.read<ProductsProvider>().refresh(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: SearchField(),
            ),
          ),
          const SliverToBoxAdapter(child: CategoryChips()),

          if (provider.status == LoadStatus.loading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (provider.status == LoadStatus.error)
            SliverFillRemaining(
              hasScrollBody: false,
              child: ErrorView(
                message: provider.errorMessage ?? 'Неизвестная ошибка',
                onRetry: () => context.read<ProductsProvider>().loadProducts(),
              ),
            )
          else if (products.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyView(
                icon: Icons.search_off,
                title: 'Ничего не найдено',
                subtitle: 'Попробуйте другой запрос или категорию',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
              sliver: SliverGrid(
                gridDelegate: productGridDelegate,
                delegate: SliverChildBuilderDelegate(
                  (context, index) => ProductCard(product: products[index]),
                  childCount: products.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
