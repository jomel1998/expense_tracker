import 'package:flutter/material.dart';

/// A spending category with a display icon and color.
class AppCategory {
  const AppCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });

  final String id;
  final String name;
  final IconData icon;
  final Color color;
}

/// Seeded Phase-1 categories (custom user categories come later).
class AppCategories {
  AppCategories._();

  static const List<AppCategory> all = [
    AppCategory(
        id: 'food',
        name: 'Food & Groceries',
        icon: Icons.restaurant,
        color: Color(0xFFE8833A)),
    AppCategory(
        id: 'transport',
        name: 'Transportation',
        icon: Icons.directions_car_filled,
        color: Color(0xFF4C8BF5)),
    AppCategory(
        id: 'shopping',
        name: 'Shopping',
        icon: Icons.shopping_bag,
        color: Color(0xFFE05297)),
    AppCategory(
        id: 'entertainment',
        name: 'Entertainment',
        icon: Icons.movie_outlined,
        color: Color(0xFF9B59B6)),
    AppCategory(
        id: 'healthcare',
        name: 'Healthcare',
        icon: Icons.favorite_outline,
        color: Color(0xFF16A085)),
    AppCategory(
        id: 'education',
        name: 'Education',
        icon: Icons.school_outlined,
        color: Color(0xFFF1C40F)),
    AppCategory(
        id: 'rent',
        name: 'Rent & Housing',
        icon: Icons.home_outlined,
        color: Color(0xFFE74C3C)),
    AppCategory(
        id: 'bills',
        name: 'Bills & Utilities',
        icon: Icons.receipt_long_outlined,
        color: Color(0xFF34495E)),
    AppCategory(
        id: 'travel',
        name: 'Travel',
        icon: Icons.flight_takeoff,
        color: Color(0xFF1ABC9C)),
    AppCategory(
        id: 'personal',
        name: 'Personal',
        icon: Icons.person_outline,
        color: Color(0xFF7F8C8D)),
    AppCategory(
        id: 'income',
        name: 'Income',
        icon: Icons.account_balance_wallet_outlined,
        color: Color(0xFF2E9E6B)),
    AppCategory(
        id: 'transfer',
        name: 'Transfer',
        icon: Icons.swap_horiz,
        color: Color(0xFF4C8BF5)),
  ];

  static const AppCategory fallback = AppCategory(
    id: 'other',
    name: 'Other',
    icon: Icons.category_outlined,
    color: Color(0xFF7F8C8D),
  );

  static AppCategory byId(String? id) {
    return all.firstWhere((c) => c.id == id, orElse: () => fallback);
  }

  /// Categories offered for expenses (excludes the income/transfer pseudo
  /// categories).
  static List<AppCategory> forExpense() =>
      all.where((c) => c.id != 'income' && c.id != 'transfer').toList();
}
