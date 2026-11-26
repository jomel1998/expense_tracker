import 'package:flutter/material.dart';

/// Brand + semantic colors for the finance app. The seed drives the Material 3
/// color scheme; the semantic colors (income/expense) are used directly.
class AppColors {
  AppColors._();

  /// Green brand seed (matches the reference design).
  static const Color seed = Color(0xFF1F7A54);

  static const Color income = Color(0xFF2E9E6B);
  static const Color expense = Color(0xFFE05247);

  /// Soft surface used for the dark "hero" cards in the design.
  static const Color heroDark = Color(0xFF14241C);

  /// Palette used to color category chips/icons when a category has no color.
  static const List<Color> categoryPalette = [
    Color(0xFFE8833A),
    Color(0xFF4C8BF5),
    Color(0xFFE05297),
    Color(0xFF9B59B6),
    Color(0xFF16A085),
    Color(0xFFF1C40F),
    Color(0xFFE74C3C),
    Color(0xFF34495E),
    Color(0xFF1ABC9C),
    Color(0xFF7F8C8D),
  ];
}
