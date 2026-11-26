enum BillingCycle {
  monthly('Monthly'),
  yearly('Yearly');

  const BillingCycle(this.label);
  final String label;

  static BillingCycle fromName(String? value) =>
      BillingCycle.values.firstWhere((c) => c.name == value,
          orElse: () => BillingCycle.monthly);
}

/// A recurring subscription (Netflix, Spotify, …).
class Subscription {
  final String id;
  final String name;
  final double amount;
  final BillingCycle cycle;
  final String categoryId;
  final DateTime nextPaymentDate;
  final bool isActive;
  final DateTime updatedAt;

  Subscription({
    required this.id,
    required this.name,
    required this.amount,
    required this.cycle,
    required this.categoryId,
    required this.nextPaymentDate,
    this.isActive = true,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  /// Normalised monthly cost for totalling.
  double get monthlyCost =>
      cycle == BillingCycle.monthly ? amount : amount / 12;

  /// Normalised annual cost.
  double get annualCost => cycle == BillingCycle.yearly ? amount : amount * 12;

  Subscription copyWith({
    String? name,
    double? amount,
    BillingCycle? cycle,
    String? categoryId,
    DateTime? nextPaymentDate,
    bool? isActive,
    DateTime? updatedAt,
  }) {
    return Subscription(
      id: id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      cycle: cycle ?? this.cycle,
      categoryId: categoryId ?? this.categoryId,
      nextPaymentDate: nextPaymentDate ?? this.nextPaymentDate,
      isActive: isActive ?? this.isActive,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'amount': amount,
        'cycle': cycle.name,
        'category_id': categoryId,
        'next_payment_date': nextPaymentDate.toIso8601String(),
        'is_active': isActive ? 1 : 0,
        'updated_at': updatedAt.toIso8601String(),
      };

  static Subscription fromMap(Map<String, dynamic> map) => Subscription(
        id: map['id'] as String,
        name: map['name'] as String,
        amount: (map['amount'] as num).toDouble(),
        cycle: BillingCycle.fromName(map['cycle'] as String?),
        categoryId: map['category_id'] as String,
        nextPaymentDate: DateTime.parse(map['next_payment_date'] as String),
        isActive: (map['is_active'] as num?) == 1,
        updatedAt: map['updated_at'] != null
            ? DateTime.parse(map['updated_at'].toString())
            : null,
      );

  Map<String, dynamic> toRemoteMap(String userId) =>
      {...toMap(), 'user_id': userId};

  static Subscription fromRemoteMap(Map<String, dynamic> map) => fromMap(map);
}
