import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../utils/formatters.dart';
import '../widgets/cart_item_tile.dart';
import '../widgets/status_views.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _checkout(BuildContext context) async {
    final total = context.read<CartProvider>().totalPrice;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Оформить заказ?'),
        content: Text('Сумма к оплате: ${formatPrice(total)}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Подтвердить'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final cart = context.read<CartProvider>();
    final order = (
      number: DateTime.now().millisecondsSinceEpoch % 100000,
      count: cart.totalCount,
      total: cart.totalPrice,
    );
    cart.clear();
    context.push('/order-success', extra: order);
  }

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Очистить корзину?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Нет'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Да'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    context.read<CartProvider>().clear();
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final items = cart.items;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Корзина'),
        actions: [
          if (!cart.isEmpty)
            IconButton(
              tooltip: 'Очистить корзину',
              onPressed: () => _confirmClear(context),
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: items.isEmpty
          ? ScrollableCenter(
              child: EmptyView(
                icon: Icons.shopping_cart_outlined,
                title: 'Корзина пуста',
                subtitle: 'Добавьте технику из каталога',
                actionLabel: 'Перейти в каталог',
                onAction: () => context.go('/'),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) => CartItemTile(item: items[index]),
            ),
      bottomNavigationBar: items.isEmpty
          ? null
          : _CartSummary(
              totalCount: cart.totalCount,
              totalPrice: cart.totalPrice,
              onCheckout: () => _checkout(context),
            ),
    );
  }
}

class _CartSummary extends StatelessWidget {
  const _CartSummary({
    required this.totalCount,
    required this.totalPrice,
    required this.onCheckout,
  });

  final int totalCount;
  final double totalPrice;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      elevation: 8,
      color: theme.colorScheme.surfaceContainer,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Итого ($totalCount шт.)',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        formatPrice(totalPrice),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: onCheckout,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                icon: const Icon(Icons.payment),
                label: const Text('Оформить заказ'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
