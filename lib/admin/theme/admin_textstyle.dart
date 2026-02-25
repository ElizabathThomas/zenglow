import 'package:flutter/material.dart';
import 'admin_colors.dart';

class AdminTextStyle {
  static const TextStyle headline = TextStyle(
    fontSize: 28, // Increased from 24
    fontWeight: FontWeight.bold,
    color: AdminColors.textPrimary,
    letterSpacing: -0.5,
  );

  static const TextStyle subheadline = TextStyle(
    fontSize: 20, // Increased from 18
    fontWeight: FontWeight.w600,
    color: AdminColors.textPrimary,
  );

  static const TextStyle bodyBold = TextStyle(
    fontSize: 16, // Increased from 14
    fontWeight: FontWeight.bold,
    color: AdminColors.textPrimary,
  );

  static const TextStyle bodyMain = TextStyle(
    fontSize: 16, // Increased from 14
    fontWeight: FontWeight.normal,
    color: AdminColors.textPrimary,
  );

  static const TextStyle bodySecondary = TextStyle(
    fontSize: 15, // Increased from 13
    fontWeight: FontWeight.normal,
    color: AdminColors.textSecondary,
  );

  static const TextStyle tableHeader = TextStyle(
    fontSize: 14, // Increased from 12
    fontWeight: FontWeight.bold,
    color: AdminColors.textSecondary,
    letterSpacing: 1.1,
  );
}
