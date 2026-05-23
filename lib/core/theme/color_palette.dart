import 'package:flutter/material.dart';

class ColorPalette {
  static const Color primary = Color(0xFF6366F1);
  static const Color primaryLight = Color(0xFF818CF8);
  static const Color primaryDark = Color(0xFF4F46E5);

  static const Color secondary = Color(0xFF10B981);
  static const Color accent = Color(0xFFF59E0B);

  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Colors.white;

  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);

  static const Color error = Color(0xFFEF4444);
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);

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
}
