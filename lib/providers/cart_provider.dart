
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  static const String _storageKey = 'damdi_cart';

  final Map<String, Product> _products = {};
  final Map<String, int> _quantities = {};

  List<Product> get products => _products.values.toList();

  int get totalItems =>
      _quantities.values.fold(0, (sum, quantity) => sum + quantity);

  double get totalPrice {
    double total = 0;
    for (final product in _products.values) {
      total += product.price * quantityOf(product.id);
    }
    return total;
  }

  double subtotalOf(String id) {
    final product = _products[id];
    if (product == null) return 0;
    return product.price * quantityOf(id);
  }

  int quantityOf(String id) => _quantities[id] ?? 0;

  Future<void> loadCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCart = prefs.getString(_storageKey);

      if (savedCart == null) return;

      final Map<String, dynamic> data =
          jsonDecode(savedCart) as Map<String, dynamic>;

      _products.clear();
      _quantities.clear();

      for (final entry in data.entries) {
        final item = entry.value as Map<String, dynamic>;
        final product = Product.fromJson(
          Map<String, dynamic>.from(item['product'] as Map),
        );

        final quantity = item['quantity'] as int;

        if (quantity > 0) {
          _products[product.id] = product;
          _quantities[product.id] = quantity;
        }
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Cart loading error: $e');
    }
  }

  Future<void> _saveCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final data = <String, dynamic>{};

      for (final product in _products.values) {
        data[product.id] = {
          'product': product.toJson(),
          'quantity': quantityOf(product.id),
        };
      }

      await prefs.setString(_storageKey, jsonEncode(data));
    } catch (e) {
      debugPrint('Cart saving error: $e');
    }
  }

  void addProduct(Product product) {
    _products[product.id] = product;
    _quantities[product.id] = quantityOf(product.id) + 1;
    notifyListeners();
    _saveCart();
  }

  void removeOne(String id) {
    if (!_quantities.containsKey(id)) return;

    if (_quantities[id]! > 1) {
      _quantities[id] = _quantities[id]! - 1;
    } else {
      _quantities.remove(id);
      _products.remove(id);
    }

    notifyListeners();
    _saveCart();
  }

  void removeProduct(String id) {
    _quantities.remove(id);
    _products.remove(id);
    notifyListeners();
    _saveCart();
  }

  void clearCart() {
    _products.clear();
    _quantities.clear();
    notifyListeners();
    _saveCart();
  }
}
