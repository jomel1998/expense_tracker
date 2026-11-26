// Unit tests for the Transaction model's serialization.
//
// Widget-level tests of the app require a live Supabase client
// (Supabase.initialize), so the smoke test here focuses on pure logic.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_2/core/constants/payment_methods.dart';
import 'package:flutter_application_2/core/enums/transaction_type.dart';
import 'package:flutter_application_2/features/accounts/domain/account.dart';
import 'package:flutter_application_2/features/bills/domain/bill.dart';
import 'package:flutter_application_2/features/budgets/domain/budget.dart';
import 'package:flutter_application_2/features/debts/domain/debt.dart';
import 'package:flutter_application_2/features/savings_goals/domain/savings_goal.dart';
import 'package:flutter_application_2/features/subscriptions/domain/subscription.dart';
import 'package:flutter_application_2/features/transactions/domain/transaction.dart';

void main() {
  test('Transaction round-trips through toMap/fromMap', () {
    final original = Transaction(
      id: 'abc',
      type: TransactionType.expense,
      title: 'Coffee',
      amount: 4.5,
      date: DateTime(2026, 1, 2, 9, 30),
      categoryId: 'food',
      paymentMethod: PaymentMethod.upi,
      note: 'morning',
      updatedAt: DateTime(2026, 1, 2, 9, 31),
    );

    final restored = Transaction.fromMap(original.toMap());

    expect(restored.id, original.id);
    expect(restored.type, original.type);
    expect(restored.title, original.title);
    expect(restored.amount, original.amount);
    expect(restored.date, original.date);
    expect(restored.categoryId, original.categoryId);
    expect(restored.paymentMethod, original.paymentMethod);
    expect(restored.note, original.note);
    expect(restored.updatedAt, original.updatedAt);
  });

  test('toRemoteMap includes the user id and signed amount is typed', () {
    final income = Transaction(
      id: 'abc',
      type: TransactionType.income,
      title: 'Salary',
      amount: 1000,
      date: DateTime(2026, 1, 2),
      categoryId: 'income',
      paymentMethod: PaymentMethod.bank,
    );

    final remote = income.toRemoteMap('user-123');

    expect(remote['user_id'], 'user-123');
    expect(remote['type'], 'income');
    expect(remote['payment_method'], 'bank');
    expect(income.signedAmount, 1000);
  });

  test('Transfer carries both account ids through the map', () {
    final transfer = Transaction(
      id: 't1',
      type: TransactionType.transfer,
      title: 'Transfer',
      amount: 500,
      date: DateTime(2026, 1, 2),
      categoryId: 'transfer',
      paymentMethod: PaymentMethod.bank,
      accountId: 'acc-from',
      transferAccountId: 'acc-to',
    );

    final restored = Transaction.fromMap(transfer.toMap());
    expect(restored.isTransfer, isTrue);
    expect(restored.accountId, 'acc-from');
    expect(restored.transferAccountId, 'acc-to');
  });

  test('Account round-trips through toMap/fromMap', () {
    final account = Account(
      id: 'a1',
      name: 'HDFC Bank',
      type: AccountType.bank,
      openingBalance: 2500.50,
    );
    final restored = Account.fromMap(account.toMap());
    expect(restored.name, 'HDFC Bank');
    expect(restored.type, AccountType.bank);
    expect(restored.openingBalance, 2500.50);
  });

  test('Budget maps period and overall/category scope', () {
    final overall = Budget(
      id: 'b1',
      categoryId: null,
      period: BudgetPeriod.monthly,
      amount: 10000,
    );
    final restored = Budget.fromMap(overall.toMap());
    expect(restored.isOverall, isTrue);
    expect(restored.period, BudgetPeriod.monthly);
    expect(restored.amount, 10000);
  });

  test('Subscription normalises monthly/annual cost and round-trips', () {
    final yearly = Subscription(
      id: 's1',
      name: 'Prime',
      amount: 1500,
      cycle: BillingCycle.yearly,
      categoryId: 'entertainment',
      nextPaymentDate: DateTime(2026, 6, 1),
    );
    expect(yearly.monthlyCost, closeTo(125, 0.001));
    expect(yearly.annualCost, 1500);

    final restored = Subscription.fromMap(yearly.toMap());
    expect(restored.cycle, BillingCycle.yearly);
    expect(restored.isActive, isTrue);
  });

  test('SavingsGoal computes fraction and completion', () {
    final goal = SavingsGoal(
      id: 'g1',
      name: 'Trip',
      targetAmount: 1000,
      savedAmount: 750,
    );
    expect(goal.fraction, closeTo(0.75, 0.001));
    expect(goal.remaining, 250);
    expect(goal.isComplete, isFalse);
  });

  test('Bill status is overdue for a past due date', () {
    final bill = Bill(
      id: 'b1',
      name: 'Electricity',
      amount: 500,
      type: BillType.electricity,
      dueDate: DateTime.now().subtract(const Duration(days: 2)),
      isRecurring: true,
    );
    expect(bill.status, BillStatus.overdue);
  });

  test('Debt tracks outstanding and settlement', () {
    final debt = Debt(
      id: 'd1',
      counterparty: 'Alex',
      direction: DebtDirection.owedToMe,
      principal: 1000,
      outstanding: 1000,
    );
    final restored = Debt.fromMap(debt.toMap());
    expect(restored.direction, DebtDirection.owedToMe);
    expect(restored.fractionPaid, 0);
    expect(restored.copyWith(outstanding: 0).isSettled, isTrue);
  });
}
