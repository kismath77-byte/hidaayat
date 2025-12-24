// lib/providers/cart_provider.dart

import 'package:flutter/material.dart';

import '../models/cart_item_model.dart';

class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  int get itemCount => _items.length;

  double get totalAmount {
    double total = 0.0;
    for (var item in _items) {
      total += item.totalValue;
    }
    return total;
  }

  // NOTE: This assumes all items in the cart will have the same currency.
  // For multi-currency carts, you'd need more complex logic.
  String get currencyType {
    if (_items.isNotEmpty) {
      return _items.first.currency;
    }
    return 'USD'; // Default currency if cart is empty
  }

  void addItem(CartItem item) {
    // // Check if the item already exists in the cart (by pkg_id)
    // int existingIndex = _items.indexWhere((i) => i.pkg_id == item.pkg_id);
    // if (existingIndex != -1) {
    //   // If exists, just increase quantity
    //   _items[existingIndex].qty += item.qty;
    // } else {
    //   // Otherwise, add new item
    //   _items.add(item);
    // }
    // notifyListeners();
    // Check if the item already exists in the cart (by pkg_id)
    int existingIndex = _items.indexWhere((i) => i.pkg_id == item.pkg_id);
    if (existingIndex != -1) {
      // If exists, just increase quantity
      _items[existingIndex].qty += item.qty;
    } else {
      // Otherwise, add new item
      _items.add(item);
    }
    notifyListeners();
  }

  void removeItem(String pkgId) {
    _items.removeWhere((item) => item.pkg_id == pkgId);
    notifyListeners();
  }

  void updateItemQuantity(String pkgId, double newQty) {
    int index = _items.indexWhere((item) => item.pkg_id == pkgId);
    if (index != -1) {
      if (newQty > 0) {
        _items[index].qty = newQty;
      } else {
        // If quantity becomes 0 or less, remove the item
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
