import 'package:flutter/material.dart';

enum BillType {
  electricity('Electricity', Icons.bolt),
  water('Water', Icons.water_drop_outlined),
  internet('Internet', Icons.wifi),
  mobile('Mobile Recharge', Icons.smartphone),
  rent('Rent', Icons.home_outlined),
  creditCard('Credit Card', Icons.credit_card),
  insurance('Insurance', Icons.shield_outlined),
  loan('Loan / EMI', Icons.account_balance),
  other('Other', Icons.receipt_long_outlined);

  const BillType(this.label, this.icon);
  final String label;
  final IconData icon;

  static BillType fromName(String? value) => BillType.values
      .firstWhere((t) => t.name == value, orElse: () => BillType.other);
}

enum BillStatus { paid, overdue, dueSoon, upcoming }

/// A bill or recurring payment with a due date.
class Bill {
  final String id;
  final String name;
  final double amount;
  final BillType type;
  final DateTime dueDate;
  final bool isRecurring;
  final DateTime? lastPaidDate;
  final DateTime updatedAt;

  Bill({
    required this.id,
    required this.name,
    required this.amount,
    required this.type,
    required this.dueDate,
    this.isRecurring = false,
    this.lastPaidDate,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  /// A non-recurring bill is "done" once paid. A recurring bill is never done;
  /// its due date advances when paid.
  bool get isSettled => !isRecurring && lastPaidDate != null;

  BillStatus get status {
    if (isSettled) return BillStatus.paid;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    if (due.isBefore(today)) return BillStatus.overdue;
    if (!due.isAfter(today.add(const Duration(days: 3)))) {
      return BillStatus.dueSoon;
    }
    return BillStatus.upcoming;
  }

  Bill copyWith({
    String? name,
    double? amount,
    BillType? type,
    DateTime? dueDate,
    bool? isRecurring,
    DateTime? lastPaidDate,
    bool clearLastPaid = false,
    DateTime? updatedAt,
  }) {
    return Bill(
      id: id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      dueDate: dueDate ?? this.dueDate,
      isRecurring: isRecurring ?? this.isRecurring,
      lastPaidDate: clearLastPaid ? null : (lastPaidDate ?? this.lastPaidDate),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'amount': amount,
        'type': type.name,
        'due_date': dueDate.toIso8601String(),
        'is_recurring': isRecurring ? 1 : 0,
        'last_paid_date': lastPaidDate?.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  static Bill fromMap(Map<String, dynamic> map) => Bill(
        id: map['id'] as String,
        name: map['name'] as String,
        amount: (map['amount'] as num).toDouble(),
        type: BillType.fromName(map['type'] as String?),
        dueDate: DateTime.parse(map['due_date'] as String),
        isRecurring: (map['is_recurring'] as num?) == 1,
        lastPaidDate: map['last_paid_date'] != null
            ? DateTime.parse(map['last_paid_date'].toString())
            : null,
        updatedAt: map['updated_at'] != null
            ? DateTime.parse(map['updated_at'].toString())
            : null,
      );

  Map<String, dynamic> toRemoteMap(String userId) =>
      {...toMap(), 'user_id': userId};

  static Bill fromRemoteMap(Map<String, dynamic> map) => fromMap(map);
}
