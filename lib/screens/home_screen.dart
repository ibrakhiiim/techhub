import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/products_provider.dart';
import '../utils/formatters.dart';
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

  Future<void> _onRefresh(BuildContext context) async {
    final provider = context.read<ProductsProvider>();
    final error = await provider.refresh();
    if (error == null || !context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Не удалось обновить: $error')));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductsProvider>();
    final products = provider.visibleProducts;
    final showPartialWarning = provider.status == LoadStatus.success &&
        provider.failedCategories.isNotEmpty;

    return RefreshIndicator(
      onRefresh: () => _onRefresh(context),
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
          if (showPartialWarning)
            SliverToBoxAdapter(
              child: _PartialLoadBanner(categories: provider.failedCategories),
            ),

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

class _PartialLoadBanner extends StatelessWidget {
  const _PartialLoadBanner({required this.categories});

  final List<String> categories;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final names = categories.map(categoryLabel).join(', ');

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: colors.onErrorContainer),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Не загрузились: $names. Потяните вниз, чтобы повторить.',
                style: TextStyle(color: colors.onErrorContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
