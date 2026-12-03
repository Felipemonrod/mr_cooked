import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFFE8590C);      // laranja forte
  static const primaryLight = Color(0xFFFF922B); // laranja claro
  static const background = Color(0xFFFFF4E6);   // creme
  static const textDark = Color(0xFF3D2C1E);     // marrom escuro
}

/// Tema global
class AppTheme {
  static ThemeData get theme => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
        ),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
}