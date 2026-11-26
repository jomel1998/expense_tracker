/// The kind of a transaction. Stored as its [name] in both SQLite and Supabase.
enum TransactionType {
  income,
  expense,
  transfer;

  static TransactionType fromName(String? value) {
    return TransactionType.values.firstWhere(
      (t) => t.name == value,
      orElse: () => TransactionType.expense,
    );
  }

  bool get isIncome => this == TransactionType.income;
  bool get isExpense => this == TransactionType.expense;
}
