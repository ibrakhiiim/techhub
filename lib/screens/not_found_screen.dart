import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/status_views.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key, required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Страница не найдена')),
      body: ScrollableCenter(
        child: ErrorView(
          icon: Icons.link_off,
          title: 'Такой страницы нет',
          message: location,
          retryLabel: 'В каталог',
          onRetry: () => context.go('/'),
        ),
      ),
    );
  }
}
