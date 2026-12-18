import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/app_user.dart';
import '../models/user_session.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/theme_provider.dart';

const _themeOptions = [
  (mode: ThemeMode.light, label: 'Светлая', icon: Icons.light_mode_outlined),
  (mode: ThemeMode.dark, label: 'Тёмная', icon: Icons.dark_mode_outlined),
  (
    mode: ThemeMode.system,
    label: 'Как в системе',
    icon: Icons.settings_suggest_outlined,
  ),
];

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Выйти из аккаунта?'),
        content: const Text('Токен будет удалён с телефона.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Выйти'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<AuthProvider>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final session = auth.session;
    final themeMode = context.watch<ThemeProvider>().themeMode;
    final cartCount = context.watch<CartProvider>().totalCount;
    final favoritesCount = context.watch<FavoritesProvider>().count;
    final errorColor = Theme.of(context).colorScheme.error;

    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: auth.isRestoring
                  ? const Center(child: CircularProgressIndicator())
                  : session == null
                      ? const _LoginForm()
                      : _AccountInfo(session: session),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                const ListTile(
                  title: Text('Тема'),
                  subtitle: Text('Сохраняется после перезапуска'),
                ),
                for (final option in _themeOptions)
                  ListTile(
                    leading: Icon(option.icon),
                    title: Text(option.label),
                    trailing: themeMode == option.mode
                        ? Icon(
                            Icons.check_circle,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        : null,
                    onTap: () =>
                        context.read<ThemeProvider>().setThemeMode(option.mode),
                  ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.shopping_cart_outlined),
                  title: const Text('В корзине'),
                  trailing: Text('$cartCount шт.'),
                  onTap: () => context.go('/cart'),
                ),
                ListTile(
                  leading: const Icon(Icons.favorite_border),
                  title: const Text('В избранном'),
                  trailing: Text('$favoritesCount'),
                  onTap: () => context.go('/favorites'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Card(
            child: ListTile(
              leading: Icon(Icons.link),
              title: Text('Deep link'),
              subtitle: Text('narxoz://store/product/121'),
            ),
          ),
          if (session != null) ...[
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: Icon(Icons.logout, color: errorColor),
                title: Text(
                  'Выйти из аккаунта',
                  style: TextStyle(color: errorColor),
                ),
                onTap: () => _confirmLogout(context),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm();

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите логин и пароль')),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    final auth = context.read<AuthProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final success = await auth.login(username, password);
    if (success) {
      messenger.showSnackBar(
        SnackBar(content: Text('Вы вошли как ${auth.session?.name ?? username}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);
    final error = auth.error;

    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Вход', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Тестовый аккаунт DummyJSON: emilys / emilyspass',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _usernameController,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.username],
            decoration: const InputDecoration(
              labelText: 'Логин',
              prefixIcon: Icon(Icons.person_outline),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            onSubmitted: (_) => _login(),
            decoration: InputDecoration(
              labelText: 'Пароль',
              prefixIcon: const Icon(Icons.lock_outline),
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                tooltip: _obscurePassword ? 'Показать' : 'Скрыть',
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword ? Icons.visibility : Icons.visibility_off,
                ),
              ),
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: 8),
            Text(error, style: TextStyle(color: theme.colorScheme.error)),
          ],
          const SizedBox(height: 12),
          FilledButton(
            onPressed: auth.isLoading ? null : _login,
            child: auth.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Войти'),
          ),
        ],
      ),
    );
  }
}

class _AccountInfo extends StatelessWidget {
  const _AccountInfo({required this.session});

  final UserSession session;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final theme = Theme.of(context);

    return Row(
      children: [
        _Avatar(user: user, fallbackName: session.name),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                session.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
              Text(
                user?.email ?? 'Проверяем токен…',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 2),
              Text(
                '🔐 ${session.maskedToken}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.user, required this.fallbackName});

  final AppUser? user;
  final String fallbackName;

  @override
  Widget build(BuildContext context) {
    final initial = Text(
      fallbackName.isEmpty ? '?' : fallbackName.characters.first.toUpperCase(),
      style: Theme.of(context).textTheme.titleLarge,
    );
    final imageUrl = user?.image ?? '';

    return CircleAvatar(
      radius: 26,
      child: imageUrl.isEmpty
          ? initial
          : ClipOval(
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                width: 52,
                height: 52,
                fit: BoxFit.cover,
                placeholder: (context, url) => initial,
                errorWidget: (context, url, error) => initial,
              ),
            ),
    );
  }
}
