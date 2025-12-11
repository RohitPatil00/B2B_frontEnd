import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

class SecureStorage {
  SharedPreferences? _prefs;

  // Optional explicit init; class will also lazily init on first use.
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  Future<SharedPreferences> _getPrefs() async {
    if (_prefs != null) return _prefs!;
    _prefs = await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<void> saveToken(String token) async {
    final prefs = await _getPrefs();
    await prefs.setString(AppConfig.tokenKey, token);
  }

  Future<String?> getToken() async {
    final prefs = await _getPrefs();
    return prefs.getString(AppConfig.tokenKey);
  }

  Future<void> clearToken() async {
    final prefs = await _getPrefs();
    await prefs.remove(AppConfig.tokenKey);
  }

  Future<void> saveUser(Map<String, dynamic> userData) async {
    final prefs = await _getPrefs();
    await prefs.setString(AppConfig.userKey, jsonEncode(userData));
  }

  Future<Map<String, dynamic>?> getUser() async {
    final prefs = await _getPrefs();
    final userString = prefs.getString(AppConfig.userKey);
    if (userString != null) {
      return jsonDecode(userString) as Map<String, dynamic>;
    }
    return null;
  }

  Future<void> clearUser() async {
    final prefs = await _getPrefs();
    await prefs.remove(AppConfig.userKey);
  }

  Future<void> saveCart(List<Map<String, dynamic>> cartData) async {
    final prefs = await _getPrefs();
    await prefs.setString(AppConfig.cartKey, jsonEncode(cartData));
  }

  Future<List<Map<String, dynamic>>> getCart() async {
    final prefs = await _getPrefs();
    final cartString = prefs.getString(AppConfig.cartKey);
    if (cartString != null) {
      final List<dynamic> cartList = jsonDecode(cartString);
      return cartList.cast<Map<String, dynamic>>();
    }
    return [];
  }

  Future<void> clearCart() async {
    final prefs = await _getPrefs();
    await prefs.remove(AppConfig.cartKey);
  }

  Future<void> clearAll() async {
    final prefs = await _getPrefs();
    await prefs.clear();
  }
}
