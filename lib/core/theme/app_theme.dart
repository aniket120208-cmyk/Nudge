import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(
        brightness: Brightness.light,
        primary: const Color(0xFF1F0E90),
        surface: Colors.white,
        background: const Color(0xFFF8F7FC),
        border: const Color(0xFFE4E2F0),
        textPrimary: const Color(0xFF14122B),
        textSecondary: const Color(0xFF6B6880),
        error: const Color(0xFFD64545),
        snackBarBackground: const Color(0xFF14122B),
        snackBarForeground: Colors.white,
      );

  static ThemeData get dark => _build(
        brightness: Brightness.dark,
        primary: const Color(0xFF8C7BFF),
        surface: const Color(0xFF191725),
        background: const Color(0xFF0E0D16),
        border: const Color(0xFF2C2940),
        textPrimary: const Color(0xFFF3F2FA),
        textSecondary: const Color(0xFFA5A1B8),
        error: const Color(0xFFFF7A7A),
        snackBarBackground: const Color(0xFF232132),
        snackBarForeground: const Color(0xFFF3F2FA),
      );

  static ThemeData _build({
    required Brightness brightness,
    required Color primary,
    required Color surface,
    required Color background,
    required Color border,
    required Color textPrimary,
    required Color textSecondary,
    required Color error,
    required Color snackBarBackground,
    required Color snackBarForeground,
  }) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        brightness: brightness,
        primary: primary,
        surface: surface,
        error: error,
      ),
      scaffoldBackgroundColor: background,
    );

    return base.copyWith(
      textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(
        bodyColor: textPrimary,
        displayColor: textPrimary,
      ),
      splashFactory: InkRipple.splashFactory,
      dividerColor: border,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: GoogleFonts.inter(
          fontSize: 14,
          color: textSecondary.withAlpha(150),
        ),
        errorStyle: GoogleFonts.inter(fontSize: 12, color: error),
        border: _border(border),
        enabledBorder: _border(border),
        focusedBorder: _border(primary, width: 1.6),
        errorBorder: _border(error),
        focusedErrorBorder: _border(error, width: 1.6),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: snackBarBackground,
        contentTextStyle: GoogleFonts.inter(
          color: snackBarForeground,
          fontSize: 13,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  static TextStyle heading({
    double size = 24,
    FontWeight weight = FontWeight.w600,
    Color? color,
  }) {
    return GoogleFonts.poppins(
      fontSize: size,
      fontWeight: weight,
      color: color ?? AppColors.textPrimary,
      height: 1.2,
    );
  }

  static TextStyle body({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color? color,
  }) {
    return GoogleFonts.inter(
      fontSize: size,
      fontWeight: weight,
      color: color ?? AppColors.textSecondary,
      height: 1.4,
    );
  }

  static OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
