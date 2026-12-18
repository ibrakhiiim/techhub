import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/products_provider.dart';
import 'providers/theme_provider.dart';
import 'services/api_service.dart';
import 'services/secure_storage_service.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = await StorageService.create();
  final themeMode = storage.loadThemeMode();
  const secureStorage = SecureStorageService();
  final session = await secureStorage.readSession();
  final api = ApiService();

  runApp(
    MultiProvider(
      providers: [
        Provider<ApiService>.value(value: api),
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(storage, initialMode: themeMode),
        ),
        ChangeNotifierProvider(
          create: (_) => ProductsProvider(api)..loadProducts(),
        ),
        ChangeNotifierProvider(create: (_) => CartProvider(storage)),
        ChangeNotifierProvider(create: (_) => FavoritesProvider(storage)),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(api, secureStorage, initialSession: session)
            ..validateSession(),
        ),
      ],
      child: const TechHubApp(),
    ),
  );
}
