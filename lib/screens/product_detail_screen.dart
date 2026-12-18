import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/products_provider.dart';
import '../services/api_service.dart';
import '../utils/error_messages.dart';
import '../utils/formatters.dart';
import '../widgets/cart_badge_button.dart';
import '../widgets/favorite_button.dart';
import '../widgets/image_carousel.dart';
import '../widgets/product_hero.dart';
import '../widgets/quantity_selector.dart';
import '../widgets/status_views.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final int? productId;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  Product? _product;
  bool _isLoading = false;
  String? _error;

  bool _canRetry = true;

  @override
  void initState() {
    super.initState();
    final id = widget.productId;
    if (id == null) {
      _error = 'Некорректная ссылка на товар';
      _canRetry = false;
      return;
    }
    _product = context.read<ProductsProvider>().findById(id);
    if (_product == null) {
      _isLoading = true;
      _fetch(id);
    }
  }

  Future<void> _fetch(int id) async {
    final api = context.read<ApiService>();
    try {
      final product = await api.fetchProductById(id);
      if (!mounted) return;
      setState(() {
        _product = product;
        _isLoading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = describeError(e);
        _canRetry = !(e is ApiException && e.isNotFound);
      });
    }
  }

  void _retry() {
    final id = widget.productId;
    if (id == null) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    _fetch(id);
  }

  @override
  Widget build(BuildContext context) {
    final product = _product;
    if (product != null) return _ProductDetailsView(product: product);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Товар'),
        leading: _backToCatalogButton(context),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ScrollableCenter(
              child: ErrorView(
                message: _error ?? 'Товар не найден',
                retryLabel: _canRetry ? 'Повторить' : 'В каталог',
                onRetry: _canRetry ? _retry : () => context.go('/'),
              ),
            ),
    );
  }
}

class _ProductDetailsView extends StatelessWidget {
  const _ProductDetailsView({required this.product});

  final Product product;

  void _addToCart(BuildContext context) {
    context.read<CartProvider>().add(product);
    final router = GoRouter.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('«${product.title}» в корзине'),
          duration: const Duration(seconds: 2),
          persist: false,
          action: SnackBarAction(
            label: 'Открыть',
            onPressed: () => router.go('/cart'),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quantity = context.watch<CartProvider>().quantityOf(product.id);

    return Scaffold(
      appBar: AppBar(
        leading: _backToCatalogButton(context),
        title: Text(product.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          FavoriteButton(product: product),
          const CartBadgeButton(),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          ImageCarousel(
            images: product.gallery,
            heroTag: productHeroTag(product.id),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (product.brand != null) _InfoChip(text: product.brand!),
                    _InfoChip(text: categoryLabel(product.category)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  product.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 16,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star_rounded, color: Colors.amber, size: 20),
                        const SizedBox(width: 4),
                        Text(
                          product.rating.toStringAsFixed(1),
                          style: theme.textTheme.titleSmall,
                        ),
                      ],
                    ),
                    Text(
                      product.inStock
                          ? 'В наличии: ${product.stock} шт.'
                          : 'Нет в наличии',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: product.inStock
                            ? Colors.green.shade600
                            : theme.colorScheme.error,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    Text(
                      formatPrice(product.price),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    if (product.hasDiscount) ...[
                      Text(
                        formatPrice(product.oldPrice),
                        style: theme.textTheme.titleMedium?.copyWith(
                          decoration: TextDecoration.lineThrough,
                          color: theme.colorScheme.outline,
                        ),
                      ),
                      Text(
                        '-${product.discountPercentage.round()}%',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.error,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Описание',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(product.description, style: theme.textTheme.bodyLarge),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: quantity == 0
              ? FilledButton.icon(
                  onPressed: product.inStock ? () => _addToCart(context) : null,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  icon: const Icon(Icons.add_shopping_cart),
                  label: Text(product.inStock ? 'В корзину' : 'Нет в наличии'),
                )
              : Row(
                  children: [
                    QuantitySelector(
                      quantity: quantity,
                      onIncrement: () => context.read<CartProvider>().add(product),
                      onDecrement: () =>
                          context.read<CartProvider>().decrement(product.id),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => context.go('/cart'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        icon: const Icon(Icons.shopping_cart_checkout),
                        label: const Text(
                          'В корзине',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(color: colors.onSecondaryContainer, fontSize: 12),
      ),
    );
  }
}

Widget? _backToCatalogButton(BuildContext context) {
  if (context.canPop()) return null;
  return IconButton(
    tooltip: 'В каталог',
    onPressed: () => context.go('/'),
    icon: const Icon(Icons.arrow_back),
  );
}
