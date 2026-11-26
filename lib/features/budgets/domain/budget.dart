/// Budget period.
enum BudgetPeriod {
  weekly('Weekly'),
  monthly('Monthly');

  const BudgetPeriod(this.label);
  final String label;

  static BudgetPeriod fromName(String? value) {
    return BudgetPeriod.values.firstWhere(
      (p) => p.name == value,
      orElse: () => BudgetPeriod.monthly,
    );
  }
}

/// A spending limit. [categoryId] null means an overall budget across all
/// expense categories.
class Budget {
  final String id;
  final String? categoryId;
  final BudgetPeriod period;
  final double amount;
  final DateTime updatedAt;

  Budget({
    required this.id,
    required this.categoryId,
    required this.period,
    required this.amount,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  bool get isOverall => categoryId == null;

  Budget copyWith({
    String? categoryId,
    bool clearCategory = false,
    BudgetPeriod? period,
    double? amount,
    DateTime? updatedAt,
  }) {
    return Budget(
      id: id,
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      period: period ?? this.period,
      amount: amount ?? this.amount,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category_id': categoryId,
      'period': period.name,
      'amount': amount,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  static Budget fromMap(Map<String, dynamic> map) {
    return Budget(
      id: map['id'] as String,
      categoryId: map['category_id'] as String?,
      period: BudgetPeriod.fromName(map['period'] as String?),
      amount: (map['amount'] as num).toDouble(),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toRemoteMap(String userId) => {
        ...toMap(),
        'user_id': userId,
      };

  static Budget fromRemoteMap(Map<String, dynamic> map) => fromMap(map);
}
