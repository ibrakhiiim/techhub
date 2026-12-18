import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../utils/formatters.dart';
import '../widgets/status_views.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({
    super.key,
    required this.orderNumber,
    required this.itemCount,
    required this.total,
  });

  final int orderNumber;
  final int itemCount;
  final double total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: ScrollableCenter(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.elasticOut,
                  builder: (context, value, child) =>
                      Transform.scale(scale: value, child: child),
                  child: Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: 64,
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Заказ оформлен!',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text('Заказ № $orderNumber', style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  '${productsCountLabel(itemCount)} на сумму ${formatPrice(total)}',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Мы свяжемся с вами, чтобы подтвердить доставку.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.outline,
                  ),
                ),
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: () => context.go('/'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(220, 52),
                  ),
                  icon: const Icon(Icons.storefront),
                  label: const Text('Вернуться в каталог'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
