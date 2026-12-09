import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static Brightness _brightness = Brightness.light;

  static bool get isDark => _brightness == Brightness.dark;

  static void apply(Brightness brightness) {
    _brightness = brightness;
  }

  static Color get primary =>
      isDark ? const Color(0xFF8C7BFF) : const Color(0xFF1F0E90);

  static Color get primarySoft =>
      isDark ? const Color(0xFF252143) : const Color(0xFFE8E6FB);

  static Color get background =>
      isDark ? const Color(0xFF0E0D16) : const Color(0xFFF8F7FC);

  static Color get surface =>
      isDark ? const Color(0xFF191725) : Colors.white;

  static Color get border =>
      isDark ? const Color(0xFF2C2940) : const Color(0xFFE4E2F0);

  static Color get dashed =>
      isDark ? const Color(0xFF3A3557) : const Color(0xFFC9C5EE);

  static Color get textPrimary =>
      isDark ? const Color(0xFFF3F2FA) : const Color(0xFF14122B);

  static Color get textSecondary =>
      isDark ? const Color(0xFFA5A1B8) : const Color(0xFF6B6880);

  static Color get success =>
      isDark ? const Color(0xFF3DCE92) : const Color(0xFF1FA970);

  static Color get successSoft =>
      isDark ? const Color(0xFF133024) : const Color(0xFFDDF7EA);

  static Color get error =>
      isDark ? const Color(0xFFFF7A7A) : const Color(0xFFD64545);

  static Color get illustrationBackground =>
      isDark ? const Color(0xFF1B1830) : const Color(0xFFF2F5FC);

  static Color get phoneOuter => const Color(0xFF2B2780);

  static Color get phoneInner => const Color(0xFF38349C);
}
