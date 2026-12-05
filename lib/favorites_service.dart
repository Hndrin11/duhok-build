
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesService extends ChangeNotifier {
  FavoritesService._();

  static final FavoritesService instance = FavoritesService._();

  static const String _storageKey = 'duhok_build_favorite_product_ids';

  final Set<String> _favoriteIds = {};

  bool _initialized = false;

  bool get isInitialized => _initialized;

  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);

  int get count => _favoriteIds.length;

  Future<void> init() async {
    if (_initialized) return;

    try {
      final preferences = await SharedPreferences.getInstance();
      final savedIds = preferences.getStringList(_storageKey) ?? [];

      _favoriteIds
        ..clear()
        ..addAll(savedIds);

      _initialized = true;
      notifyListeners();
    } catch (error) {
      debugPrint('Favorites initialization error: $error');
      _initialized = true;
    }
  }

  bool isFavorite(dynamic productId) {
    if (productId == null) return false;
    return _favoriteIds.contains(productId.toString());
  }

  Future<void> toggle(dynamic productId) async {
    if (productId == null) return;

    final id = productId.toString();

    if (_favoriteIds.contains(id)) {
      _favoriteIds.remove(id);
    } else {
      _favoriteIds.add(id);
    }

    notifyListeners();
    await _save();
  }

  Future<void> remove(dynamic productId) async {
    if (productId == null) return;

    final removed = _favoriteIds.remove(productId.toString());

    if (removed) {
      notifyListeners();
      await _save();
    }
  }

  Future<void> clear() async {
    if (_favoriteIds.isEmpty) return;

    _favoriteIds.clear();
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    try {
      final preferences = await SharedPreferences.getInstance();

      await preferences.setStringList(
        _storageKey,
        _favoriteIds.toList(),
      );
    } catch (error) {
      debugPrint('Favorites saving error: $error');
    }
  }
}
