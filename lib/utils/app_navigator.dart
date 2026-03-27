import 'package:flutter/material.dart';

/// Global notifier to switch tabs in AppShell from anywhere in the app.
/// Usage: AppNavigator.switchTab(2); // Switch to Rides tab
final ValueNotifier<int?> _tabSwitchNotifier = ValueNotifier<int?>(null);

class AppNavigator {
  AppNavigator._();

  static ValueNotifier<int?> get tabNotifier => _tabSwitchNotifier;

  /// Switch the main app tab bar to [index].
  /// 0 = Home, 1 = Feed, 2 = Rides, 3 = Profile
  static void switchTab(int index) {
    _tabSwitchNotifier.value = index;
    // Reset immediately so the same value can be set again later
    Future.microtask(() => _tabSwitchNotifier.value = null);
  }
}
