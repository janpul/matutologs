import 'package:flutter/material.dart';

class AppColors {
    static const Color primaryBlue = Color(0xFF1E3A8A);
  static const Color accentGreen = Color(0xFF10B981);
  static const Color backgroundLight = Color(0xFFF3F6F8);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF1F2937);
  static const Color textLight = Colors.white;
  static const Color hintGray = Color(0xFF9CA3AF);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF059669), Color(0xFF34D399)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static List<BoxShadow> softShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.04),
      blurRadius: 15,
      spreadRadius: 2,
      offset: const Offset(0, 8),
    ),
  ];

  static Color get overlay => textDark.withValues(alpha: 0.5);
}