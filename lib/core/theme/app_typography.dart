import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTypography {
  AppTypography._();

  static TextStyle get displayLarge => GoogleFonts.inter(
      fontSize: 48, fontWeight: FontWeight.bold, letterSpacing: -1.5);
  static TextStyle get displayMedium => GoogleFonts.inter(
      fontSize: 36, fontWeight: FontWeight.bold, letterSpacing: -1);

  static TextStyle get headingLarge => GoogleFonts.inter(
      fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: -0.5);
  static TextStyle get headingMedium => GoogleFonts.inter(
      fontSize: 24, fontWeight: FontWeight.w600, letterSpacing: -0.5);
  static TextStyle get headingSmall =>
      GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w600);

  static TextStyle get titleLarge =>
      GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600);
  static TextStyle get titleMedium =>
      GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600);
  static TextStyle get titleSmall =>
      GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500);

  static TextStyle get bodyLarge =>
      GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.normal);
  static TextStyle get bodyMedium =>
      GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.normal);
  static TextStyle get bodySmall =>
      GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.normal);

  static TextStyle get labelLarge =>
      GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500);
  static TextStyle get labelMedium =>
      GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500);
  static TextStyle get labelSmall => GoogleFonts.inter(
      fontSize: 10, fontWeight: FontWeight.w500, letterSpacing: 0.5);
}
