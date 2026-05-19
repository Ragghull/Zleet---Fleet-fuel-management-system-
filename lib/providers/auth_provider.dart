import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  static const _keyLoggedIn = 'is_logged_in';
  static const _adminEmail = 'admin@zleet.com';
  static const _adminPassword = '1234';

  bool _isLoggedIn = false;
  bool _isLoading = true;

  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _loadLoginState();
  }

  Future<void> _loadLoginState() async {
    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = prefs.getBool(_keyLoggedIn) ?? false;
    _isLoading = false;
    notifyListeners();
  }

  /// Returns null on success, or an error message string on failure.
  Future<String?> login(String email, String password) async {
    final trimmedEmail = email.trim().toLowerCase();
    final trimmedPassword = password.trim();

    if (trimmedEmail != _adminEmail || trimmedPassword != _adminPassword) {
      return 'Invalid Credentials';
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLoggedIn, true);
    _isLoggedIn = true;
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyLoggedIn);
    _isLoggedIn = false;
    notifyListeners();
  }
}
