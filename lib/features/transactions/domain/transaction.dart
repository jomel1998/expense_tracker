import 'package:flutter_application_2/core/constants/payment_methods.dart';
import 'package:flutter_application_2/core/enums/transaction_type.dart';

/// A single money movement (income, expense, or transfer).
///
/// Column names in [toMap] match both the local SQLite cache and the Supabase
/// `transactions` table, so one mapping serves both. Sync/ownership columns
/// (user_id, is_dirty, is_deleted) are handled by the storage layer.
class Transaction {
  final String id;
  final TransactionType type;
  final String title;
  final double amount;
  final DateTime date;
  final String categoryId;
  final PaymentMethod paymentMethod;
  final String? note;
  final String? receiptUrl;

  /// Account this transaction belongs to (source account for a transfer).
  final String? accountId;

  /// Destination account for a transfer (null otherwise).
  final String? transferAccountId;

  final DateTime updatedAt;

  Transaction({
    required this.id,
    required this.type,
    required this.title,
    required this.amount,
    required this.date,
    required this.categoryId,
    required this.paymentMethod,
    this.note,
    this.receiptUrl,
    this.accountId,
    this.transferAccountId,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  bool get isIncome => type.isIncome;
  bool get isTransfer => type == TransactionType.transfer;

  /// Signed amount: positive for income, negative for expense.
  double get signedAmount => isIncome ? amount : -amount;

  Transaction copyWith({
    TransactionType? type,
    String? title,
    double? amount,
    DateTime? date,
    String? categoryId,
    PaymentMethod? paymentMethod,
    String? note,
    String? receiptUrl,
    String? accountId,
    String? transferAccountId,
    DateTime? updatedAt,
  }) {
    return Transaction(
      id: id,
      type: type ?? this.type,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      categoryId: categoryId ?? this.categoryId,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      note: note ?? this.note,
      receiptUrl: receiptUrl ?? this.receiptUrl,
      accountId: accountId ?? this.accountId,
      transferAccountId: transferAccountId ?? this.transferAccountId,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.name,
      'title': title,
      'amount': amount,
      'date': date.toIso8601String(),
      'category_id': categoryId,
      'payment_method': paymentMethod.name,
      'note': note,
      'receipt_url': receiptUrl,
      'account_id': accountId,
      'transfer_account_id': transferAccountId,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  static Transaction fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'] as String,
      type: TransactionType.fromName(map['type'] as String?),
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      date: DateTime.parse(map['date'] as String),
      categoryId: map['category_id'] as String,
      paymentMethod: PaymentMethod.fromName(map['payment_method'] as String?),
      note: map['note'] as String?,
      receiptUrl: map['receipt_url'] as String?,
      accountId: map['account_id'] as String?,
      transferAccountId: map['transfer_account_id'] as String?,
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'].toString())
          : null,
    );
  }

  /// Payload for Supabase (adds the owning user id).
  Map<String, dynamic> toRemoteMap(String userId) {
    return {
      ...toMap(),
      'user_id': userId,
    };
  }

  static Transaction fromRemoteMap(Map<String, dynamic> map) => fromMap(map);
}
