# TechHub 📱💻

**TechHub** is an online electronics store built with Flutter: smartphones, laptops, tablets and accessories loaded live from a REST API, with a persistent cart, favorites, dark mode and deep links.

Final project — *Cross-Platform Mobile Application Development*, Narxoz University.

## Features

| Area | What's inside |
| --- | --- |
| Screens & navigation | Catalog, Product details, Cart, Favorites, Profile, Order success — **GoRouter** with a bottom `NavigationBar` (`StatefulShellRoute`) |
| UI/UX | **Hero** animation (catalog → product), **PageView** photo carousel, **Pull-to-Refresh**, responsive grid (2 → 5 columns), no RenderFlex overflow |
| State management | **Provider** (`ChangeNotifier`): `ProductsProvider`, `CartProvider`, `FavoritesProvider`, `ThemeProvider`, `AuthProvider` |
| Multi-screen sync | Add to cart on the Product screen → cart badge updates on every screen instantly |
| Networking | `http` → [DummyJSON](https://dummyjson.com) REST API, parallel requests with `Future.wait`, timeout |
| Resilience | One failed category doesn't break the catalog (warning banner); a broken product is skipped; failed pull-to-refresh keeps the old data; different messages for offline / timeout / bad data |
| 3 UI states | Loading spinner → Success grid → Error with **Retry** |
| Persistence | Theme, cart and favorites saved with `SharedPreferences` + `jsonEncode`; theme is loaded **before `runApp()`**; product images cached on disk (`cached_network_image`) |
| Auth & security | Real login via `POST /auth/login`; JWT stored in `flutter_secure_storage` (Android KeyStore / iOS Keychain) and sent as `Authorization: Bearer` to `GET /auth/me`; expired token → automatic logout |
| Performance | `context.select` in product cards — only the changed card rebuilds |
| Tests | Unit tests for models, cart persistence and API error handling (`MockClient`) |
| Theme | Light, dark or system theme, saved on disk |
| Cart UX | Swipe to delete with **Undo**, order confirmation screen |
| Deep linking | `narxoz://store/product/<id>` opens the product directly |
| Search | Real-time search with **400 ms debounce**, category filter and sorting (price, rating) |
| Branding | Custom app icon and native splash screen |

## Architecture

```
lib/
├── main.dart                 # loads storage before runApp(), sets up MultiProvider
├── app.dart                  # MaterialApp.router + light/dark theme
├── models/                   # Product, CartItem, UserSession (fromJson / toJson)
├── services/                 # ApiService (http), StorageService (SharedPreferences), SecureStorageService
├── providers/                # ChangeNotifier stores
├── router/                   # GoRouter config (deep-link friendly nested routes)
├── screens/                  # Home, ProductDetail, Cart, Favorites, Profile, NotFound
├── widgets/                  # reusable UI: ProductCard, CartBadgeButton, ImageCarousel, ...
├── theme/                    # Material 3 themes
└── utils/                    # price / category formatters
```

Data flow: **Screen → Provider → Service → API / disk**. Screens never call `http` or `SharedPreferences` directly.

State is updated **immutably**: providers never mutate their collections in place — every change creates a new `Map` and then calls `notifyListeners()`.

All network calls go through one method, `ApiService._send`, whose `try/catch` turns `SocketException` / `TimeoutException` into a readable `ApiException`; the **Retry** button simply calls `loadProducts()` again.

## Dependencies

| Package | Why it is used |
| --- | --- |
| [`provider`](https://pub.dev/packages/provider) | Global state management (`ChangeNotifier`, `context.watch` / `read` / `select`) |
| [`http`](https://pub.dev/packages/http) | REST API requests to DummyJSON |
| [`go_router`](https://pub.dev/packages/go_router) | Declarative navigation and deep links (`narxoz://store/product/<id>`) |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) | Theme, cart and favorites saved on disk as JSON |
| [`flutter_secure_storage`](https://pub.dev/packages/flutter_secure_storage) | Encrypted storage of the auth token (KeyStore / Keychain) |
| [`cached_network_image`](https://pub.dev/packages/cached_network_image) | Product images cached on disk, visible offline |
| [`flutter_native_splash`](https://pub.dev/packages/flutter_native_splash) *(dev)* | Native splash screen |
| [`flutter_launcher_icons`](https://pub.dev/packages/flutter_launcher_icons) *(dev)* | Custom app icon |
| [`flutter_lints`](https://pub.dev/packages/flutter_lints) *(dev)* | Static analysis rules (const constructors, final locals, etc.) |

## Getting started

```bash
flutter pub get
dart run flutter_launcher_icons        # app icon
dart run flutter_native_splash:create  # splash screen
flutter run
```

Run tests:

```bash
flutter test
```

### Test the deep link (Android)

```bash
adb shell am start -W -a android.intent.action.VIEW -d "narxoz://store/product/121" kz.narxoz.techhub
```

(Replace `kz.narxoz.techhub` with the `applicationId` from `android/app/build.gradle(.kts)`.)

### "Kill App & Restart" test

1. Add items to the cart, mark favorites, switch to dark theme.
2. Swipe the app away from Recent Apps (force quit).
3. Open it again → theme, cart (with badge and total) and favorites are restored.

## API

`GET https://dummyjson.com/products/category/{smartphones|laptops|tablets|mobile-accessories}`
`GET https://dummyjson.com/products/{id}`
`POST https://dummyjson.com/auth/login` · `GET https://dummyjson.com/auth/me` (Bearer token)

Test account: `emilys` / `emilyspass`.

## Screenshots

| Catalog | Product | Favorites |
| :---: | :---: | :---: |
| <img src="docs/screenshots/catalog.png" width="220"> | <img src="docs/screenshots/product.png" width="220"> | <img src="docs/screenshots/favorites.png" width="220"> |

| Cart | Order placed | Profile |
| :---: | :---: | :---: |
| <img src="docs/screenshots/cart.png" width="220"> | <img src="docs/screenshots/order.png" width="220"> | <img src="docs/screenshots/profile.png" width="220"> |

| Badges synced (cart + favorites) |
| :---: |
| <img src="docs/screenshots/badges.png" width="220"> |
