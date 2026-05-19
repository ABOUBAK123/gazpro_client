import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_service.dart';

class AuthProvider extends ChangeNotifier {
  String? _token;
  Map<String, dynamic>? _user;
  bool _loading = false;

  bool get isAuth    => _token != null;
  bool get loading   => _loading;
  Map<String, dynamic>? get user => _user;

  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    final name  = prefs.getString('user_name');
    final phone = prefs.getString('user_phone');
    if (_token != null && name != null) {
      _user = {'name': name, 'phone': phone};
    }
    notifyListeners();
  }

  Future<void> register(String name, String phone, String address, String password) async {
    _loading = true; notifyListeners();
    try {
      final res = await ApiService.post('/auth/register', {
        'name': name, 'phone': phone, 'address': address, 'password': password,
      });
      await _saveSession(res);
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<void> login(String phone, String password) async {
    _loading = true; notifyListeners();
    try {
      final res = await ApiService.post('/auth/login', {
        'phone': phone, 'password': password,
      });
      await _saveSession(res);
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<void> _saveSession(Map<String, dynamic> res) async {
    _token = res['token'];
    _user  = res['user'];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', _token!);
    await prefs.setString('user_name',  _user?['name'] ?? '');
    await prefs.setString('user_phone', _user?['phone'] ?? '');
  }

  Future<void> logout() async {
    _token = null; _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }
}
