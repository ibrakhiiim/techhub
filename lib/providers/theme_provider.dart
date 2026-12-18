import 'dart:async';

import 'package:flutter/material.dart';

import '../services/storage_service.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._storage, {required bool isDark}) : _isDark = isDark;

  final StorageService _storage;
  bool _isDark;

  bool get isDark => _isDark;

  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  void toggleTheme() {
    _isDark = !_isDark;
    notifyListeners();
    unawaited(_storage.saveIsDark(_isDark));
  }
}
