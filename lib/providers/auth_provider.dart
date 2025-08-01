import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  String _userType = ''; // 'admin' or 'teacher'
  String _userId = '';

  bool get isLoggedIn => _isLoggedIn;
  String get userType => _userType;
  String get userId => _userId;

  // Initialize auth state from shared preferences
  Future<void> initializeAuth() async {
    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    _userType = prefs.getString('userType') ?? '';
    _userId = prefs.getString('userId') ?? '';
    notifyListeners();
  }

  // Login method
  Future<bool> login(String username, String password, String userType) async {
    // Mock authentication - allow any non-empty credentials
    if (username.trim().isNotEmpty && password.trim().isNotEmpty) {
      _isLoggedIn = true;
      _userType = userType;
      _userId = username;

      // Save to shared preferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('userType', userType);
      await prefs.setString('userId', username);

      notifyListeners();
      return true;
    }
    return false;
  }

  // Logout method
  Future<void> logout() async {
    _isLoggedIn = false;
    _userType = '';
    _userId = '';

    // Clear shared preferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    notifyListeners();
  }
}

