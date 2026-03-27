import 'package:flutter/material.dart';

class RoleProvider extends ChangeNotifier {
  String _currentRole = 'passenger'; // default passenger
  bool _hasCompletedDriverOnboarding = false;

  String get currentRole => _currentRole;
  bool get isDriver => _currentRole == 'driver';
  bool get isPassenger => _currentRole == 'passenger';
  bool get hasCompletedDriverOnboarding => _hasCompletedDriverOnboarding;

  void setRole(String role) {
    _currentRole = role;
    notifyListeners();
  }

  void setDriverOnboardingComplete() {
    _hasCompletedDriverOnboarding = true;
    _currentRole = 'driver';
    notifyListeners();
  }

  void toggleRole() {
    _currentRole = _currentRole == 'driver' ? 'passenger' : 'driver';
    notifyListeners();
  }

  bool shouldShowDriverOnboarding() {
    return !_hasCompletedDriverOnboarding && _currentRole == 'driver';
  }
}
