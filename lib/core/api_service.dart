import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'constants.dart';

class ApiService {
  static Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static Future<dynamic> get(String path) async {
    try {
      final res = await http.get(
        Uri.parse('$kBaseUrl$path'),
        headers: await _headers(),
      ).timeout(const Duration(seconds: 15));
      return _parse(res);
    } on Exception catch (e) {
      throw Exception(_friendlyError(e));
    }
  }

  static Future<dynamic> post(String path, Map<String, dynamic> body) async {
    try {
      final res = await http.post(
        Uri.parse('$kBaseUrl$path'),
        headers: await _headers(),
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 15));
      return _parse(res);
    } on Exception catch (e) {
      throw Exception(_friendlyError(e));
    }
  }

  static dynamic _parse(http.Response res) {
    try {
      final data = jsonDecode(utf8.decode(res.bodyBytes));
      if (res.statusCode >= 200 && res.statusCode < 300) return data;
      throw Exception(data['message'] ?? 'Erreur serveur (${res.statusCode})');
    } catch (_) {
      if (res.statusCode >= 200 && res.statusCode < 300) rethrow;
      throw Exception('Erreur serveur (${res.statusCode})');
    }
  }

  static String _friendlyError(Exception e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('socketexception') || msg.contains('host lookup') || msg.contains('failed host')) {
      return 'Impossible de joindre le serveur. Vérifiez votre connexion internet.';
    }
    if (msg.contains('timeout') || msg.contains('timeoutexception')) {
      return 'Le serveur met trop de temps à répondre. Réessayez.';
    }
    return e.toString().replaceFirst('Exception: ', '');
  }
}
