import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary palette
  static const Color primary = Color(0xFF6366F1);
  static const Color primaryLight = Color(0xFF818CF8);
  static const Color primaryDark = Color(0xFF4F46E5);

  // Semantic colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Category colors
  static const Color food = Color(0xFFE57373);
  static const Color groceries = Color(0xFF81C784);
  static const Color transportation = Color(0xFF64B5F6);
  static const Color fuel = Color(0xFFFFB74D);
  static const Color medical = Color(0xFFE53935);
  static const Color utilities = Color(0xFFFFD54F);
  static const Color shopping = Color(0xFFBA68C8);
  static const Color entertainment = Color(0xFF4DD0E1);
  static const Color education = Color(0xFF7986CB);
  static const Color family = Color(0xFFF06292);
  static const Color other = Color(0xFF90A4AE);

  static Color getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return food;
      case 'groceries':
        return groceries;
      case 'transportation':
        return transportation;
      case 'fuel':
        return fuel;
      case 'medical':
        return medical;
      case 'utilities':
        return utilities;
      case 'shopping':
        return shopping;
      case 'entertainment':
        return entertainment;
      case 'education':
        return education;
      case 'family':
        return family;
      default:
        return other;
    }
  }

  // Light theme
  static final light = _LightColors();
  // Dark theme
  static final dark = _DarkColors();

  static var textSecondary;
}

class _LightColors {
  final Color background = const Color(0xFFF8FAFC);
  final Color surface = Colors.white;
  final Color surfaceVariant = const Color(0xFFF1F5F9);
  final Color primary = AppColors.primary;
  final Color secondary = const Color(0xFF10B981);
  final Color textPrimary = const Color(0xFF1E293B);
  final Color textSecondary = const Color(0xFF64748B);
  final Color textMuted = const Color(0xFF94A3B8);
  final Color divider = const Color(0xFFE2E8F0);
  final Color inputBackground = const Color(0xFFF1F5F9);
  final Color error = AppColors.error;
  final Color success = AppColors.success;
  final Color warning = AppColors.warning;
}

class _DarkColors {
  final Color background = const Color(0xFF0F172A);
  final Color surface = const Color(0xFF1E293B);
  final Color surfaceVariant = const Color(0xFF334155);
  final Color primary = AppColors.primaryLight;
  final Color secondary = const Color(0xFF34D399);
  final Color textPrimary = const Color(0xFFF1F5F9);
  final Color textSecondary = const Color(0xFFCBD5E1);
  final Color textMuted = const Color(0xFF64748B);
  final Color divider = const Color(0xFF334155);
  final Color inputBackground = const Color(0xFF334155);
  final Color error = const Color(0xFFFCA5A5);
  final Color success = const Color(0xFF6EE7B7);
  final Color warning = const Color(0xFFFCD34D);
}
