import 'package:flutter/material.dart';

/// Payment methods used to tag and filter transactions (maps to the
/// All / Cash / Card / Bank / UPI chips in the design).
enum PaymentMethod {
  cash('Cash', Icons.payments_outlined),
  card('Card', Icons.credit_card),
  bank('Bank', Icons.account_balance_outlined),
  upi('UPI', Icons.qr_code_2);

  const PaymentMethod(this.label, this.icon);

  final String label;
  final IconData icon;

  static PaymentMethod fromName(String? value) {
    return PaymentMethod.values.firstWhere(
      (m) => m.name == value,
      orElse: () => PaymentMethod.cash,
    );
  }
}
