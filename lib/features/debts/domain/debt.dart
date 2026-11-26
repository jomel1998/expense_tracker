/// Whether the user owes money or is owed money.
enum DebtDirection {
  iOwe('I Owe'),
  owedToMe('Owed to Me');

  const DebtDirection(this.label);
  final String label;

  static DebtDirection fromName(String? value) => DebtDirection.values
      .firstWhere((d) => d.name == value, orElse: () => DebtDirection.iOwe);
}

/// A loan or debt (borrowed or lent), tracking the outstanding balance.
class Debt {
  final String id;
  final String counterparty;
  final DebtDirection direction;
  final double principal;
  final double outstanding;
  final double interestRate;
  final DateTime? dueDate;
  final DateTime updatedAt;

  Debt({
    required this.id,
    required this.counterparty,
    required this.direction,
    required this.principal,
    required this.outstanding,
    this.interestRate = 0,
    this.dueDate,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  bool get isSettled => outstanding <= 0;
  double get fractionPaid =>
      principal <= 0 ? 0 : (1 - (outstanding / principal)).clamp(0, 1);

  Debt copyWith({
    String? counterparty,
    DebtDirection? direction,
    double? principal,
    double? outstanding,
    double? interestRate,
    DateTime? dueDate,
    bool clearDueDate = false,
    DateTime? updatedAt,
  }) {
    return Debt(
      id: id,
      counterparty: counterparty ?? this.counterparty,
      direction: direction ?? this.direction,
      principal: principal ?? this.principal,
      outstanding: outstanding ?? this.outstanding,
      interestRate: interestRate ?? this.interestRate,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'counterparty': counterparty,
        'direction': direction.name,
        'principal': principal,
        'outstanding': outstanding,
        'interest_rate': interestRate,
        'due_date': dueDate?.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  static Debt fromMap(Map<String, dynamic> map) => Debt(
        id: map['id'] as String,
        counterparty: map['counterparty'] as String,
        direction: DebtDirection.fromName(map['direction'] as String?),
        principal: (map['principal'] as num).toDouble(),
        outstanding: (map['outstanding'] as num).toDouble(),
        interestRate: (map['interest_rate'] as num?)?.toDouble() ?? 0,
        dueDate: map['due_date'] != null
            ? DateTime.parse(map['due_date'].toString())
            : null,
        updatedAt: map['updated_at'] != null
            ? DateTime.parse(map['updated_at'].toString())
            : null,
      );

  Map<String, dynamic> toRemoteMap(String userId) =>
      {...toMap(), 'user_id': userId};

  static Debt fromRemoteMap(Map<String, dynamic> map) => fromMap(map);
}
