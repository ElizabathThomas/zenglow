import 'package:flutter/material.dart';
import 'admin_colors.dart';

class AdminTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      primaryColor: AdminColors.primary,
      scaffoldBackgroundColor: AdminColors.background,
      cardTheme: CardThemeData(
        color: AdminColors.cardBackground,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AdminColors.cardBackground,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AdminColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: IconThemeData(color: AdminColors.textPrimary),
      ),
      colorScheme: ColorScheme.fromSeed(
        seedColor: AdminColors.primary,
        primary: AdminColors.primary,
        secondary: AdminColors.secondary,
        surface: AdminColors.cardBackground,
        error: AdminColors.error,
      ),
    );
  }
}
