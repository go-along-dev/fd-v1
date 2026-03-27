import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brightness state for theme-dependent colors
  static Brightness _brightness = Brightness.light;
  static bool get isDark => _brightness == Brightness.dark;
  static void updateBrightness(Brightness brightness) {
    if (_brightness != brightness) {
      // print('🎨 AppColors: Updating brightness from $_brightness to $brightness');
      _brightness = brightness;
    }
  }

  // Primary Green (per design spec) - constant, doesn't change with theme
  static const Color primary = Color(0xFF00E676);
  static const Color primaryDark = Color(0xFF00C853);
  static const Color primaryLight = Color(0xFF66FFA6);

  // Theme-dependent primary surfaces
  static Color get primarySurface =>
      isDark ? const Color(0xFF0D2E1A) : const Color(0xFFE8F5E9);
  static Color get primaryMuted =>
      isDark ? const Color(0xFF1A4D2E) : const Color(0xFFB9F6CA);

  // Secondary/Accent - constant
  static const Color accent = Color(0xFF66FFA6);
  static const Color accentGlow = Color(0xFF66FFA6);

  // Gradients - constant
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00E676), Color(0xFF00C853)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00E676), Color(0xFF66FFA6)],
  );

  static const LinearGradient darkGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A2E35), Color(0xFF0D1B21)],
  );

  // Theme-dependent gradient
  static LinearGradient get cardGradient => isDark
      ? const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1A2E35), Color(0xFF162A31)],
        )
      : const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFFAFCFA)],
        );

  // Surfaces - theme-dependent
  static Color get background =>
      isDark ? const Color(0xFF0D1B21) : const Color(0xFFF1FFF5);
  static Color get bg =>
      isDark ? const Color(0xFF0D1B21) : const Color(0xFFF1FFF5);
  static Color get surface =>
      isDark ? const Color(0xFF1A2E35) : const Color(0xFFFFFFFF);
  static Color get surfaceVariant =>
      isDark ? const Color(0xFF162A31) : const Color(0xFFF5FFF8);
  static Color get card =>
      isDark ? const Color(0xFF1A2E35) : const Color(0xFFFFFFFF);

  // Borders - theme-dependent
  static Color get border =>
      isDark ? const Color(0xFF2C4A52) : const Color(0xFFE8F4EC);
  static Color get borderLight =>
      isDark ? const Color(0xFF243E46) : const Color(0xFFF0F8F3);
  static Color get borderDark =>
      isDark ? const Color(0xFF3A5A64) : const Color(0xFFD0E0D6);

  // Text - theme-dependent
  static Color get textPrimary =>
      isDark ? const Color(0xFFFFFFFF) : const Color(0xFF1A2E35);
  static Color get textSecondary =>
      isDark ? const Color(0xFFB0BEC5) : const Color(0xFF607D8B);
  static Color get textTertiary =>
      isDark ? const Color(0xFF78909C) : const Color(0xFF90A4AE);
  static Color get textMuted =>
      isDark ? const Color(0xFF546E7A) : const Color(0xFFB0BEC5);
  // These don't change with theme
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnDark = Color(0xFFFFFFFF);

  // Teal/Cyan - base color constant, backgrounds theme-dependent
  static const Color teal = Color(0xFF00BFA5);
  static Color get tealBg =>
      isDark ? const Color(0xFF003D33) : const Color(0xFFE0F7F4);
  static Color get tealBorder =>
      isDark ? const Color(0xFF00695C) : const Color(0xFFB2EBE0);

  // Semantic - Success - base color constant, backgrounds theme-dependent
  static const Color success = Color(0xFF00C853);
  static Color get successBg =>
      isDark ? const Color(0xFF0D2E1A) : const Color(0xFFE8F5E9);
  static Color get successBorder =>
      isDark ? const Color(0xFF2E7D32) : const Color(0xFFA5D6A7);

  // Semantic - Warning - base colors constant, backgrounds theme-dependent
  static const Color warning = Color(0xFFFFA726);
  static const Color warn = Color(0xFFFFA726);
  static Color get warningBg =>
      isDark ? const Color(0xFF2E1A00) : const Color(0xFFFFF3E0);
  static Color get warnBg =>
      isDark ? const Color(0xFF2E1A00) : const Color(0xFFFFF3E0);
  static Color get warningBorder =>
      isDark ? const Color(0xFF8D6E00) : const Color(0xFFFFCC80);
  static Color get warnBorder =>
      isDark ? const Color(0xFF8D6E00) : const Color(0xFFFFCC80);

  // Semantic - Error/Danger - base colors constant, backgrounds theme-dependent
  static const Color error = Color(0xFFEF5350);
  static const Color danger = Color(0xFFEF5350);
  static Color get errorBg =>
      isDark ? const Color(0xFF3E1212) : const Color(0xFFFDE8E8);
  static Color get dangerBg =>
      isDark ? const Color(0xFF3E1212) : const Color(0xFFFDE8E8);
  static Color get errorBorder =>
      isDark ? const Color(0xFF8B3A3A) : const Color(0xFFEF9A9A);
  static Color get dangerBorder =>
      isDark ? const Color(0xFF8B3A3A) : const Color(0xFFEF9A9A);

  // Semantic - Info - base color constant, backgrounds theme-dependent
  static const Color info = Color(0xFF42A5F5);
  static Color get infoBg =>
      isDark ? const Color(0xFF0D1B3E) : const Color(0xFFE3F2FD);
  static Color get infoBorder =>
      isDark ? const Color(0xFF1A4D8B) : const Color(0xFF90CAF9);

  // Nav bar glassmorphism - theme-dependent
  static Color get glassWhite => isDark
      ? const Color(0xFF1A2E35).withValues(alpha: 0.92)
      : const Color(0xFFFFFFFF).withValues(alpha: 0.88);
  static Color get glassBorder => isDark
      ? const Color(0xFF2C4A52).withValues(alpha: 0.4)
      : const Color(0xFFFFFFFF).withValues(alpha: 0.4);
  static Color get glassOverlay => isDark
      ? const Color(0xFF000000).withValues(alpha: 0.15)
      : const Color(0xFF000000).withValues(alpha: 0.02);

  // Shadows - theme-dependent
  static Color get shadowColor => isDark
      ? Colors.black.withValues(alpha: 0.2)
      : const Color(0xFF1A2E35).withValues(alpha: 0.06);
  static Color get shadowColorLight => isDark
      ? Colors.black.withValues(alpha: 0.1)
      : const Color(0xFF1A2E35).withValues(alpha: 0.03);
  static Color get shadowColorDark => isDark
      ? Colors.black.withValues(alpha: 0.3)
      : const Color(0xFF1A2E35).withValues(alpha: 0.10);
  static Color shadowGreen = const Color(0xFF00E676).withValues(alpha: 0.20);

  // Star / Rating - constant
  static const Color star = Color(0xFFFFB300);

  // Online/Active indicator - constant
  static const Color online = Color(0xFF00C853);

  // Dark charcoal shades - theme-dependent (inverted in dark mode)
  static Color get dark =>
      isDark ? const Color(0xFFE0E0E0) : const Color(0xFF263238);
  static Color get darkLight =>
      isDark ? const Color(0xFFBDBDBD) : const Color(0xFF37474F);

  // Disabled states - base constant, background theme-dependent
  static const Color disabled = Color(0xFFBDBDBD);
  static Color get disabledBg =>
      isDark ? const Color(0xFF1A2E35) : const Color(0xFFF5F5F5);

  // Overlay - constant
  static Color overlay = const Color(0xFF000000).withValues(alpha: 0.5);
  static Color overlayLight = const Color(0xFF000000).withValues(alpha: 0.3);
}
