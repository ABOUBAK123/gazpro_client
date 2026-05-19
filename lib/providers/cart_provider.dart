import 'package:flutter/material.dart';
import '../models/store.dart';

class CartItem {
  final GasProduct product;
  final Store store;
  int qty;
  CartItem({required this.product, required this.store, this.qty = 1});
  double get subtotal => product.unitPrice * qty;
}

class CartProvider extends ChangeNotifier {
  Store? _store;
  final List<CartItem> _items = [];
  double _deliveryFee = 0;

  Store?         get store       => _store;
  List<CartItem> get items       => List.unmodifiable(_items);
  bool           get isEmpty     => _items.isEmpty;
  int            get itemCount   => _items.fold(0, (s, i) => s + i.qty);
  double         get subtotal    => _items.fold(0.0, (s, i) => s + i.subtotal);
  double         get deliveryFee => _deliveryFee;
  double         get total       => subtotal + _deliveryFee;

  void setDeliveryFee(double fee) {
    _deliveryFee = fee;
    notifyListeners();
  }

  int qtyOf(String productId) =>
      _items.where((i) => i.product.id == productId).firstOrNull?.qty ?? 0;

  void add(Store store, GasProduct product) {
    if (_store != null && _store!.id != store.id) {
      _items.clear();
    }
    _store = store;
    final existing = _items.where((i) => i.product.id == product.id).firstOrNull;
    if (existing != null) {
      if (existing.qty < product.quantity) existing.qty++;
    } else {
      _items.add(CartItem(product: product, store: store));
    }
    notifyListeners();
  }

  void decrement(String productId) {
    final item = _items.where((i) => i.product.id == productId).firstOrNull;
    if (item == null) return;
    if (item.qty <= 1) {
      _items.removeWhere((i) => i.product.id == productId);
      if (_items.isEmpty) _store = null;
    } else {
      item.qty--;
    }
    notifyListeners();
  }

  void remove(String productId) {
    _items.removeWhere((i) => i.product.id == productId);
    if (_items.isEmpty) _store = null;
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _store = null;
    notifyListeners();
  }
}
