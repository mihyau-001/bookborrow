import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryGreen = Color(0xFF2ECC71);
  static const Color darkGreen = Color(0xFF27AE60);
  static const Color lightGreen = Color(0xFF58D68D);
  static const Color mintGreen = Color(0xFFAAF0D1);
  static const Color paleGreen = Color(0xFFE8F8F5);
  static const Color accentOrange = Color(0xFFFF9800);
  static const Color errorRed = Color(0xFFE74C3C);
  static const Color warningYellow = Color(0xFFF39C12);
  static const Color white = Color(0xFFFFFFFF);
  static const Color darkText = Color(0xFF2C3E50);
  static const Color greyText = Color(0xFF7F8C8D);
  static const Color lightGrey = Color(0xFFECF0F1);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      primaryColor: primaryGreen,
      scaffoldBackgroundColor: paleGreen,
      colorScheme: const ColorScheme.light(
        primary: primaryGreen,
        secondary: darkGreen,
        error: errorRed,
        surface: white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryGreen,
        foregroundColor: white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: white,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryGreen,
        foregroundColor: white,
      ),
    );
  }

  static LinearGradient get primaryGradient {
    return const LinearGradient(
      colors: [primaryGreen, darkGreen],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  static LinearGradient get lightGradient {
    return const LinearGradient(
      colors: [paleGreen, white],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );
  }
}