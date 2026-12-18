import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/catalog_api.dart';

class ShopStore extends ChangeNotifier {
  ShopStore(this.prefs) : darkMode = prefs.getBool('darkMode') ?? false {
    final saved = prefs.getString(cartKey);
    if (saved == null) return;
    try {
      final rows = jsonDecode(saved) as List<dynamic>;
      _cart.addAll(rows.map(
        (row) => CartItem.fromJson(row as Map<String, dynamic>),
      ));
      _cart.removeWhere((item) => item.quantity <= 0);
    } catch (_) {
      _cart.clear();
    }
  }

  static String get cartKey => CatalogApi.isDemo ? 'cart' : 'brandCart';
  final SharedPreferences prefs;
  bool darkMode;
  final List<CartItem> _cart = [];
  List<CartItem> get cart => List.unmodifiable(_cart);
  int get count => _cart.fold(0, (sum, item) => sum + item.quantity);
  double get total => _cart.fold(0.0, (sum, item) => sum + item.total);

  Future<void> changeQuantity(Product product, int delta) async {
    final index = _cart.indexWhere((item) => item.product.id == product.id);
    final current = index < 0 ? 0 : _cart[index].quantity;
    final next = current + delta;
    if (index < 0 && next > 0) {
      _cart.add(CartItem(product: product, quantity: next));
    } else if (index >= 0 && next <= 0) {
      _cart.removeAt(index);
    } else if (index >= 0) {
      _cart[index] = CartItem(product: product, quantity: next);
    } else {
      return;
    }
    notifyListeners();
    await prefs.setString(
        cartKey, jsonEncode(_cart.map((item) => item.toJson()).toList()));
  }

  Future<void> setDarkMode(bool value) async {
    darkMode = value;
    notifyListeners();
    await prefs.setBool('darkMode', value);
  }
}
