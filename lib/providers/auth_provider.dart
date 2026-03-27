import 'package:flutter/material.dart';
import '../models/user.dart';
import '../core/api_client.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  UserModel? _currentUser;
  bool _isLoading = false;

  bool get isLoggedIn => _isLoggedIn;
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String get userRole => _currentUser?.role ?? 'passenger';

  Future<void> checkAuth() async {
    try {
      final response = await ApiClient.instance.get('/auth/me');
      _currentUser = UserModel.fromJson(response.data);
      _isLoggedIn = true;
      notifyListeners();
    } catch (_) {
      _isLoggedIn = false;
      _currentUser = null;
      notifyListeners();
    }
  }

  Future<void> login(String phone, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await ApiClient.instance.post('/auth/login', data: {
        'phone': phone,
        'password': password,
      });
      final token = response.data['access_token'];
      ApiClient.instance.setToken(token);
      await checkAuth();
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void logout() {
    ApiClient.instance.setToken(null);
    _currentUser = null;
    _isLoggedIn = false;
    notifyListeners();
  }
}
