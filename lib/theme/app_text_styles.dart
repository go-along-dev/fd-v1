import 'package:flutter/material.dart';
import 'dart:io' show Platform;
import 'app_colors.dart';

/// SF Pro on iOS, Roboto on Android — system-native typography
class AppTextStyles {
  AppTextStyles._();

  static String get _displayFont {
    try {
      return Platform.isIOS ? '.SF Pro Display' : 'Roboto';
    } catch (_) {
      return 'Roboto';
    }
  }

  static String get _textFont {
    try {
      return Platform.isIOS ? '.SF Pro Text' : 'Roboto';
    } catch (_) {
      return 'Roboto';
    }
  }

  // ─── Display / Headlines ───
  static TextStyle get displayLarge => TextStyle(
        fontFamily: _displayFont,
        fontSize: 34,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
        height: 1.12,
        letterSpacing: -0.5,
      );

  static TextStyle get displayMedium => TextStyle(
        fontFamily: _displayFont,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        height: 1.15,
        letterSpacing: -0.3,
      );

  static TextStyle get h1 => TextStyle(
        fontFamily: _displayFont,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        height: 1.2,
        letterSpacing: -0.2,
      );

  static TextStyle get h2 => TextStyle(
        fontFamily: _displayFont,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        height: 1.25,
      );

  static TextStyle get h3 => TextStyle(
        fontFamily: _displayFont,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        height: 1.3,
      );

  // ─── Body ───
  static TextStyle get bodyLarge => TextStyle(
        fontFamily: _textFont,
        fontSize: 17,
        fontWeight: FontWeight.w400,
        color: AppColors.textPrimary,
        height: 1.5,
      );

  static TextStyle get body => TextStyle(
        fontFamily: _textFont,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
        height: 1.5,
      );

  static TextStyle get bodySmall => TextStyle(
        fontFamily: _textFont,
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
        height: 1.45,
      );

  // ─── Labels ───
  static TextStyle get labelLarge => TextStyle(
        fontFamily: _textFont,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      );

  static TextStyle get labelMedium => TextStyle(
        fontFamily: _textFont,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      );

  static TextStyle get labelSmall => TextStyle(
        fontFamily: _textFont,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppColors.textTertiary,
        letterSpacing: 0.5,
      );

  // ─── Button ───
  static TextStyle get buttonLarge => TextStyle(
        fontFamily: _displayFont,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: Colors.white,
        letterSpacing: 0.2,
      );

  static TextStyle get button => TextStyle(
        fontFamily: _displayFont,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      );

  static TextStyle get buttonSmall => TextStyle(
        fontFamily: _textFont,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      );

  // ─── Caption ───
  static TextStyle get caption => TextStyle(
        fontFamily: _textFont,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.textTertiary,
      );

  // ─── Special ───
  static TextStyle get statNumber => TextStyle(
        fontFamily: _displayFont,
        fontSize: 28,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
        letterSpacing: -0.5,
      );

  static TextStyle get price => TextStyle(
        fontFamily: _displayFont,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: AppColors.primary,
        letterSpacing: -0.3,
      );

  static TextStyle get navLabel => TextStyle(
        fontFamily: _textFont,
        fontSize: 10,
        fontWeight: FontWeight.w500,
        color: AppColors.textTertiary,
      );

  static TextStyle get chipLabel => TextStyle(
        fontFamily: _textFont,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: AppColors.textSecondary,
      );

  static TextStyle get tabLabel => TextStyle(
        fontFamily: _textFont,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
      );
}
