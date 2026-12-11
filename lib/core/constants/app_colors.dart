import 'package:flutter/material.dart';

abstract class AppColors {
  // Brand Colors
  static const Color primary = Color(0xFF151D31);
  static const Color secondary = Color(0xFF333C4B);
  static const Color accent = Color(0xFF455A64);

  // Neutral - Light
  static const Color lightBackground = Color(0xFFF3F3F3);
  static const Color lightSurface = Colors.white;
  static const Color lightTextPrimary = Color(0xFF151D31);
  static const Color lightTextSecondary = Color(0xFFB0B0B0);

  // Neutral - Dark
  static const Color darkBackground = Color(0xFF171823);
  static const Color darkSurface = Color(0xFF212330);
  static const Color darkTextPrimary = Color(0xFFF3F3F3);
  static const Color darkTextSecondary = Color(0xFF8E8E93);

  // Status
  static const Color error = Color(0xFFEF233C);
  static const Color success = Color(0xFF34A853);
}