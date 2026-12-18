import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/sort_option.dart';
import '../providers/products_provider.dart';
import '../utils/formatters.dart';
import '../widgets/category_chips.dart';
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
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.devices_other_rounded,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            const Text(
              'TechHub',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: const [ThemeToggleButton()],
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
          if (provider.status == LoadStatus.success && products.isNotEmpty)
            SliverToBoxAdapter(child: _CatalogHeader(count: products.length)),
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

class _CatalogHeader extends StatelessWidget {
  const _CatalogHeader({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final sort = context.watch<ProductsProvider>().sort;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              productsCountLabel(count),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ),
          PopupMenuButton<SortOption>(
            initialValue: sort,
            tooltip: 'Сортировка',
            onSelected: (option) =>
                context.read<ProductsProvider>().setSort(option),
            itemBuilder: (context) => [
              for (final option in SortOption.values)
                PopupMenuItem(value: option, child: Text(option.label)),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.sort, size: 18, color: theme.colorScheme.primary),
                  const SizedBox(width: 4),
                  Text(
                    sort.label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
