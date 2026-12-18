# TechHub 📱💻

**TechHub** is an online electronics store built with Flutter: smartphones, laptops, tablets and accessories loaded live from a REST API, with a persistent cart and dark mode.

Final project — *Cross-Platform Mobile Application Development*, Narxoz University.

## Features

| Area | What's inside |
| --- | --- |
| Screens & navigation | Catalog, Product details, Cart, Profile — connected with **GoRouter** |
| UI/UX | **Hero** animation (catalog → product), **PageView** photo carousel, **Pull-to-Refresh**, responsive grid (2 → 5 columns), no RenderFlex overflow |
| State management | **Provider** (`ChangeNotifier`): `ProductsProvider`, `CartProvider`, `ThemeProvider` |
| Multi-screen sync | Add to cart on the Product screen → cart badge updates on every screen instantly |
| Networking | `http` → [DummyJSON](https://dummyjson.com) REST API, parallel requests with `Future.wait`, timeout |
| 3 UI states | Loading spinner → Success grid → Error with **Retry** |
| Persistence | Theme and cart saved with `SharedPreferences` + `jsonEncode`; theme is loaded **before `runApp()`** |

## Architecture

```
lib/
├── main.dart                 # loads storage before runApp(), sets up MultiProvider
├── app.dart                  # MaterialApp.router + light/dark theme
├── models/                   # Product, CartItem (fromJson / toJson)
├── services/                 # ApiService (http), StorageService (SharedPreferences)
├── providers/                # ChangeNotifier stores
├── router/                   # GoRouter config
├── screens/                  # Home, ProductDetail, Cart, Profile, NotFound
├── widgets/                  # reusable UI: ProductCard, CartBadgeButton, ImageCarousel, ...
├── theme/                    # Material 3 themes
└── utils/                    # price / category formatters, error messages
```

Data flow: **Screen → Provider → Service → API / disk**. Screens never call `http` or `SharedPreferences` directly.

State is updated **immutably**: providers never mutate their collections in place — every change creates a new collection and then calls `notifyListeners()`.

All network calls go through one method, `ApiService._send`, whose `try/catch` turns `SocketException` / `TimeoutException` into a readable `ApiException`; the **Retry** button simply calls `loadProducts()` again.

## Dependencies

| Package | Why it is used |
| --- | --- |
| [`provider`](https://pub.dev/packages/provider) | Global state management (`ChangeNotifier`, `context.watch` / `context.read`) |
| [`http`](https://pub.dev/packages/http) | REST API requests to DummyJSON |
| [`go_router`](https://pub.dev/packages/go_router) | Declarative navigation between screens |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) | Theme and cart saved on disk as JSON |
| [`flutter_lints`](https://pub.dev/packages/flutter_lints) *(dev)* | Static analysis rules (const constructors, final locals, etc.) |

## Getting started

```bash
flutter pub get
flutter run
```

Run tests:

```bash
flutter test
```

### "Kill App & Restart" test

1. Add items to the cart and switch to dark theme.
2. Swipe the app away from Recent Apps (force quit).
3. Open it again → theme and cart (with badge and total) are restored.

## API

`GET https://dummyjson.com/products/category/{smartphones|laptops|tablets|mobile-accessories}`
`GET https://dummyjson.com/products/{id}`

## Roadmap

- [ ] Real-time search with debounce
- [ ] Favorites (bookmarks) saved on disk
- [ ] Offline image cache
- [ ] Login with secure token storage
- [ ] Deep linking `narxoz://store/product/<id>`
- [ ] Custom app icon and splash screen
- [ ] Unit tests

## Screenshots

| Catalog | Product | Cart |
| :---: | :---: | :---: |
| <img src="docs/screenshots/catalog.png" width="220"> | <img src="docs/screenshots/product.png" width="220"> | <img src="docs/screenshots/cart.png" width="220"> |

| Error + Retry | Dark mode | Profile |
| :---: | :---: | :---: |
| <img src="docs/screenshots/error.png" width="220"> | <img src="docs/screenshots/dark.png" width="220"> | <img src="docs/screenshots/profile.png" width="220"> |
