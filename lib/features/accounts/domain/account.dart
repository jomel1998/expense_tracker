import 'package:flutter/material.dart';

/// Kinds of money containers. Each carries a default icon + color used across
/// the UI.
enum AccountType {
  cash('Cash', Icons.payments_outlined, Color(0xFF2E9E6B)),
  bank('Bank Account', Icons.account_balance_outlined, Color(0xFF4C8BF5)),
  savings('Savings', Icons.savings_outlined, Color(0xFF16A085)),
  creditCard('Credit Card', Icons.credit_card, Color(0xFFE05297)),
  debitCard('Debit Card', Icons.credit_card_outlined, Color(0xFF9B59B6)),
  wallet('Digital Wallet', Icons.account_balance_wallet_outlined,
      Color(0xFFE8833A)),
  other('Other', Icons.account_balance_wallet, Color(0xFF7F8C8D));

  const AccountType(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  static AccountType fromName(String? value) {
    return AccountType.values.firstWhere(
      (t) => t.name == value,
      orElse: () => AccountType.other,
    );
  }
}

/// A money container (wallet, bank account, card, …). The live balance is
/// derived from [openingBalance] plus the transactions that touch it.
class Account {
  final String id;
  final String name;
  final AccountType type;
  final double openingBalance;
  final DateTime updatedAt;

  Account({
    required this.id,
    required this.name,
    required this.type,
    required this.openingBalance,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  IconData get icon => type.icon;
  Color get color => type.color;

  Account copyWith({
    String? name,
    AccountType? type,
    double? openingBalance,
    DateTime? updatedAt,
  }) {
    return Account(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      openingBalance: openingBalance ?? this.openingBalance,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'opening_balance': openingBalance,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  static Account fromMap(Map<String, dynamic> map) {
    return Account(
      id: map['id'] as String,
      name: map['name'] as String,
      type: AccountType.fromName(map['type'] as String?),
      openingBalance: (map['opening_balance'] as num).toDouble(),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toRemoteMap(String userId) => {
        ...toMap(),
        'user_id': userId,
      };

  static Account fromRemoteMap(Map<String, dynamic> map) => fromMap(map);
}
