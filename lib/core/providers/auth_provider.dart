import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../db/auth_helper.dart';

class AuthProvider extends ChangeNotifier {
  final AuthHelper _authHelper = AuthHelper();

  bool _isAuthenticated = false;
  String? _userName;
  String? _userEmail;
  String? _userProfilePicPath;
  String? _errorMessage;

  bool get isAuthenticated => _isAuthenticated;
  String? get userName => _userName;
  String? get userEmail => _userEmail;
  String? get userProfilePicPath => _userProfilePicPath;
  String? get errorMessage => _errorMessage;

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    _userEmail = prefs.getString('user_email');
    _userName = prefs.getString('user_name');
    _userProfilePicPath = prefs.getString('user_profile_pic');
    _isAuthenticated = _userEmail != null;
    notifyListeners();
  }

  Future<void> setProfilePicture(String filePath) async {
    try {
      _userProfilePicPath = filePath;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_profile_pic', filePath);
      notifyListeners();
    } catch (e) {
      _setError('Failed to save profile picture: ${e.toString()}');
    }
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final exists = await _authHelper.emailExists(email);
      if (exists) {
        _setError('An account with this email already exists.');
        return false;
      }

      await _authHelper.insertUser(name, email, password);
      _isAuthenticated = true;
      _userName = name;
      _userEmail = email.toLowerCase();
      _setError(null);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_email', _userEmail!);
      await prefs.setString('user_name', _userName!);
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to sign up: ${e.toString()}');
      return false;
    }
  }

  Future<bool> login({required String email, required String password}) async {
    try {
      final user = await _authHelper.login(email, password);
      if (user == null) {
        _setError('Invalid email or password.');
        return false;
      }

      _isAuthenticated = true;
      _userName = user.name;
      _userEmail = user.email.toLowerCase();
      _setError(null);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_email', _userEmail!);
      await prefs.setString('user_name', _userName!);

      notifyListeners();
      return true;
    } catch (e) {
      _setError('Login failed. Please try again.');
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _isAuthenticated = false;
    _userName = null;
    _userEmail = null;
    _errorMessage = null;
    notifyListeners();
  }
}
