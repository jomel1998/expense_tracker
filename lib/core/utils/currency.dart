import 'package:intl/intl.dart';

/// INR (₹) currency formatting.
class Currency {
  Currency._();

  static final NumberFormat _inr = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final NumberFormat _compact = NumberFormat.compactCurrency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  /// e.g. ₹7,620.00
  static String format(num amount) => _inr.format(amount);

  /// Signed value: +₹10,000.00 for income, -₹250.00 for expense.
  static String signed(num amount, {required bool isIncome}) {
    final sign = isIncome ? '+' : '-';
    return '$sign${_inr.format(amount.abs())}';
  }

  /// Short form for tight spaces, e.g. ₹7.62K.
  static String compact(num amount) => _compact.format(amount);
}
