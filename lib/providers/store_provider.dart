import 'package:flutter/material.dart';
import '../core/api_service.dart';
import '../models/store.dart';
import '../models/order.dart';

class StoreProvider extends ChangeNotifier {
  List<Store> _stores = [];
  List<Order> _orders = [];
  bool _loading = false;
  String? _error;
  double _deliveryFee = 0;
  Store? _lockedStore;

  List<Store> get stores      => _stores;
  List<Order> get orders      => _orders;
  bool        get loading     => _loading;
  String?     get error       => _error;
  double      get deliveryFee => _deliveryFee;
  Store?      get lockedStore => _lockedStore;
  bool        get isLocked    => _lockedStore != null;

  void setLockedStore(Store store) {
    _lockedStore = store;
    notifyListeners();
  }

  Future<void> fetchStores() async {
    _loading = true; _error = null; notifyListeners();
    try {
      final res = await ApiService.get('/stores');
      _stores = (res['data'] as List? ?? res as List? ?? [])
          .map((s) => Store.fromJson(s))
          .where((s) => s.status == 'active')
          .toList();
      _deliveryFee = (res['deliveryFee'] as num?)?.toDouble() ?? 0;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _stores = _demoStores();
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<Store?> fetchStoreDetail(String storeId) async {
    try {
      final res = await ApiService.get('/stores/$storeId');
      return Store.fromJson(res['data'] ?? res);
    } catch (_) {
      return _stores.where((s) => s.id == storeId).firstOrNull;
    }
  }

  Future<Order> createOrder({
    required String storeId,
    required String storeName,
    required String brand,
    required String weight,
    required int quantity,
    required double unitPrice,
    required String deliveryAddress,
    required String clientName,
    required String clientPhone,
    double deliveryFee = 0,
    String? note,
  }) async {
    final res = await ApiService.post('/orders', {
      'storeId'        : storeId,
      'brand'          : brand,
      'weight'         : weight,
      'quantity'       : quantity,
      'unitPrice'      : unitPrice,
      'totalPrice'     : unitPrice * quantity + deliveryFee,
      'deliveryFee'    : deliveryFee,
      'deliveryAddress': deliveryAddress,
      'clientName'     : clientName,
      'clientPhone'    : clientPhone,
      'note'           : note,
    });
    final order = Order.fromJson(res['data'] ?? res);
    _orders.insert(0, order);
    notifyListeners();
    return order;
  }

  Future<void> fetchMyOrders(String phone) async {
    _loading = true; notifyListeners();
    try {
      final res = await ApiService.get('/orders/client/$phone');
      _orders = (res['data'] as List? ?? [])
          .map((o) => Order.fromJson(o))
          .toList();
    } catch (_) {
    } finally {
      _loading = false; notifyListeners();
    }
  }

  List<Store> _demoStores() => [
    Store(id: 'demo1', storeName: 'Gaz Express Abidjan', ownerName: 'M. Koné',
          phone: '+225 07 00 00 00', address: 'Cocody, Abidjan', status: 'active',
          products: [
            GasProduct(id: 'p1', brand: 'Total', weight: '6', quantity: 50, unitPrice: 4500),
            GasProduct(id: 'p2', brand: 'Total', weight: '12', quantity: 30, unitPrice: 8500),
            GasProduct(id: 'p3', brand: 'Oryx', weight: '6', quantity: 20, unitPrice: 4200),
          ]),
    Store(id: 'demo2', storeName: 'Station Gaz Yopougon', ownerName: 'Mme. Touré',
          phone: '+225 05 00 00 00', address: 'Yopougon, Abidjan', status: 'active',
          products: [
            GasProduct(id: 'p4', brand: 'Oryx', weight: '12', quantity: 15, unitPrice: 8000),
            GasProduct(id: 'p5', brand: 'Shell', weight: '6', quantity: 40, unitPrice: 4700),
          ]),
  ];
}
