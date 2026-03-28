import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../models/user.dart';

class AuthProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  UserModel? _currentUser;
  bool _isLoggedIn = false;
  bool _isLoading = false;
  bool _otpSent = false;
  String? _pendingPhone;
  String? _pendingName;
  String? _pendingRole;

  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  bool get otpSent => _otpSent;
  String? get pendingPhone => _pendingPhone;
  UserModel? get currentUser => _currentUser;
  String get userRole => _currentUser?.role ?? 'passenger';
  bool get isDriver => userRole == 'driver';

  AuthProvider() {
    _initialize();
  }

  Future<void> _initialize() async {
    await loadSavedSession();
  }

  Future<void> sendOtp({
    required String phone,
    required String name,
    required String role,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _supabase.auth.signInWithOtp(phone: phone);
      _pendingPhone = phone;
      _pendingName = name;
      _pendingRole = role;
      _otpSent = true;
    } catch (e) {
      debugPrint('Send OTP error: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> verifyOtp(String otp) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _supabase.auth.verifyOTP(
        phone: _pendingPhone!,
        token: otp,
        type: OtpType.sms,
      );
      if (response.session != null) {
        await _syncWithBackend();
      }
    } catch (e) {
      debugPrint('Verify OTP error: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> resendOtp() async {
    if (_pendingPhone == null) return;
    await _supabase.auth.signInWithOtp(phone: _pendingPhone!);
  }

  Future<void> _syncWithBackend() async {
    try {
      final response = await ApiService.instance.syncUser(
        name: _pendingName ?? 'User',
        phone: _pendingPhone ?? '',
        role: _pendingRole ?? 'passenger',
      );
      _currentUser = response;
      _isLoggedIn = true;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_logged_in', true);
      await prefs.setString('user_id', _currentUser!.id);
      await prefs.setString('user_name', _currentUser!.name);
      await prefs.setString('user_phone', _currentUser!.phone);
      await prefs.setString('user_role', _currentUser!.role);
      notifyListeners();
    } catch (e) {
      debugPrint('Sync error: $e');
      // Minimal fallback to allow session to continue locally if backend is down
      _currentUser = UserModel(
        id: _supabase.auth.currentUser?.id ?? 'local',
        name: _pendingName ?? 'User',
        phone: _pendingPhone ?? '',
        profession: '',
        city: '',
        age: 0,
        rating: 0.0,
        role: _pendingRole ?? 'passenger',
        isVerified: true,
      );
      _isLoggedIn = true;
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_logged_in', true);
      await prefs.setString('user_id', _currentUser!.id);
      await prefs.setString('user_name', _currentUser!.name);
      await prefs.setString('user_phone', _currentUser!.phone);
      await prefs.setString('user_role', _currentUser!.role);
      notifyListeners();
    }
  }

  Future<void> loadSavedSession() async {
    final prefs = await SharedPreferences.getInstance();
    final loggedIn = prefs.getBool('is_logged_in') ?? false;
    final session = _supabase.auth.currentSession;

    if (loggedIn && session != null) {
      _currentUser = UserModel(
        id: prefs.getString('user_id') ?? '',
        name: prefs.getString('user_name') ?? '',
        phone: prefs.getString('user_phone') ?? '',
        role: prefs.getString('user_role') ?? 'passenger',
        profession: prefs.getString('user_profession') ?? '',
        city: prefs.getString('user_city') ?? '',
        age: prefs.getInt('user_age') ?? 0,
        rating: prefs.getDouble('user_rating') ?? 0.0,
        isVerified: true,
      );
      _isLoggedIn = true;
      notifyListeners();
    }

    _supabase.auth.onAuthStateChange.listen((data) {
      if (data.event == AuthChangeEvent.signedOut) {
        _isLoggedIn = false;
        _currentUser = null;
        notifyListeners();
      }
    });
  }

  Future<void> logout() async {
    await _supabase.auth.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _currentUser = null;
    _isLoggedIn = false;
    _otpSent = false;
    _pendingPhone = null;
    _pendingName = null;
    _pendingRole = null;
    notifyListeners();
  }

  Future<void> updateRole(String role) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await ApiService.instance.syncUser(
        name: _currentUser?.name ?? 'User',
        phone: _currentUser?.phone ?? '',
        role: role,
      );
      _currentUser = response;
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_role', role);
      notifyListeners();
    } catch (e) {
      debugPrint('Update role error: $e');
      if (_currentUser != null) {
        _currentUser = UserModel(
          id: _currentUser!.id,
          name: _currentUser!.name,
          phone: _currentUser!.phone,
          role: role,
          profession: _currentUser!.profession,
          city: _currentUser!.city,
          age: _currentUser!.age,
          rating: _currentUser!.rating,
          isVerified: _currentUser!.isVerified,
        );
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_role', role);
        notifyListeners();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile({
    String? name,
    String? email,
    String? phone,
    String? profilePhoto,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await ApiService.instance.syncUser(
        name: name ?? _currentUser?.name ?? 'User',
        phone: phone ?? _currentUser?.phone ?? '',
        role: userRole,
      );
      _currentUser = response;
      
      final prefs = await SharedPreferences.getInstance();
      if (name != null) await prefs.setString('user_name', name);
      if (phone != null) await prefs.setString('user_phone', phone);
      notifyListeners();
    } catch (e) {
      debugPrint('Update profile error: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
