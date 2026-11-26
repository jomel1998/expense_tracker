/// A savings target (e.g. emergency fund, vacation).
class SavingsGoal {
  final String id;
  final String name;
  final double targetAmount;
  final double savedAmount;
  final DateTime? targetDate;
  final DateTime updatedAt;

  SavingsGoal({
    required this.id,
    required this.name,
    required this.targetAmount,
    this.savedAmount = 0,
    this.targetDate,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  double get remaining => (targetAmount - savedAmount).clamp(0, targetAmount);
  double get fraction =>
      targetAmount <= 0 ? 0 : (savedAmount / targetAmount).clamp(0, 1);
  bool get isComplete => savedAmount >= targetAmount && targetAmount > 0;

  SavingsGoal copyWith({
    String? name,
    double? targetAmount,
    double? savedAmount,
    DateTime? targetDate,
    bool clearTargetDate = false,
    DateTime? updatedAt,
  }) {
    return SavingsGoal(
      id: id,
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      savedAmount: savedAmount ?? this.savedAmount,
      targetDate: clearTargetDate ? null : (targetDate ?? this.targetDate),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'target_amount': targetAmount,
        'saved_amount': savedAmount,
        'target_date': targetDate?.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  static SavingsGoal fromMap(Map<String, dynamic> map) => SavingsGoal(
        id: map['id'] as String,
        name: map['name'] as String,
        targetAmount: (map['target_amount'] as num).toDouble(),
        savedAmount: (map['saved_amount'] as num?)?.toDouble() ?? 0,
        targetDate: map['target_date'] != null
            ? DateTime.parse(map['target_date'].toString())
            : null,
        updatedAt: map['updated_at'] != null
            ? DateTime.parse(map['updated_at'].toString())
            : null,
      );

  Map<String, dynamic> toRemoteMap(String userId) =>
      {...toMap(), 'user_id': userId};

  static SavingsGoal fromRemoteMap(Map<String, dynamic> map) => fromMap(map);
}
