import 'package:flutter/material.dart';

class AppColors {
  // Luxury Burgundy Theme
  static const Color primary = Color(0xFF6B1C3D); // Deep burgundy/maroon
  static const Color primaryDark = Color(0xFF4A1229); // Darker burgundy
  static const Color primaryLight = Color(0xFF8B2549); // Lighter burgundy
  static const Color secondary = Color(0xFFD4A574); // Tan/beige secondary

  static const Color accent = Color(0xFFD4AF37); // Gold accent
  static const Color accentLight = Color(0xFFF4E4C1); // Light gold

  static const Color background = Color(0xFFF8F5F2); // Warm off-white
  static const Color cardBackground = Color(0xFFFFFFFF); // Pure white

  static const Color textPrimary = Color(0xFF2C2C2C); // Dark gray
  static const Color textSecondary = Color(0xFF6B6B6B); // Medium gray
  static const Color textLight = Color(0xFF9B9B9B); // Light gray

  static const Color success = Color(0xFF2E7D32); // Green
  static const Color warning = Color(0xFFED6C02); // Orange
  static const Color error = Color(0xFFD32F2F); // Red
  static const Color info = Color(0xFF0288D1); // Blue
  static const Color pending = Color(0xFFFFA726); // Amber for pending
  static const Color inputBackground = Color(
    0xFFF0F0F0,
  ); // Light gray for inputs

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6B1C3D), Color(0xFF8B2549)],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD4AF37), Color(0xFFF4E4C1)],
  );
}
