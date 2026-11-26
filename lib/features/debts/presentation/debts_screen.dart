import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application_2/core/theme/app_colors.dart';
import 'package:flutter_application_2/core/utils/currency.dart';
import 'package:flutter_application_2/features/debts/domain/debt.dart';
import 'package:flutter_application_2/features/debts/presentation/add_edit_debt_screen.dart';
import 'package:flutter_application_2/features/debts/presentation/providers/debts_providers.dart';

class DebtsScreen extends ConsumerWidget {
  const DebtsScreen({super.key});

  void _addEdit(BuildContext context, {existing}) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => AddEditDebtScreen(existing: existing),
    ));
  }

  Future<void> _recordPayment(
      BuildContext context, WidgetRef ref, Debt debt) async {
    final controller = TextEditingController();
    final amount = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Record payment • ${debt.counterparty}'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration:
              const InputDecoration(labelText: 'Amount', prefixText: '₹ '),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () =>
                Navigator.pop(ctx, double.tryParse(controller.text.trim())),
            child: const Text('Record'),
          ),
        ],
      ),
    );
    if (amount != null && amount > 0) {
      await ref.read(debtsNotifierProvider.notifier).recordPayment(debt, amount);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final debts = ref.watch(debtsListProvider);
    final iOwe = ref.watch(totalIOweProvider);
    final owedToMe = ref.watch(totalOwedToMeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Debts & Loans')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addEdit(context),
        icon: const Icon(Icons.add),
        label: const Text('Debt'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Row(
            children: [
              Expanded(
                child: _SummaryCard(
                    label: 'I Owe', value: iOwe, color: AppColors.expense),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryCard(
                    label: 'Owed to Me',
                    value: owedToMe,
                    color: AppColors.income),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (debts.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text('No debts or loans tracked.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    )),
              ),
            )
          else
            for (final debt in debts)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(debt.counterparty,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16)),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: (debt.direction == DebtDirection.iOwe
                                      ? AppColors.expense
                                      : AppColors.income)
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              debt.direction.label,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: debt.direction == DebtDirection.iOwe
                                    ? AppColors.expense
                                    : AppColors.income,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 20),
                            onPressed: () =>
                                _addEdit(context, existing: debt),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: debt.fractionPaid,
                          minHeight: 6,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            debt.isSettled
                                ? 'Settled'
                                : '${Currency.format(debt.outstanding)} of ${Currency.format(debt.principal)} left',
                            style: theme.textTheme.bodySmall,
                          ),
                          if (!debt.isSettled)
                            FilledButton.tonal(
                              onPressed: () =>
                                  _recordPayment(context, ref, debt),
                              child: const Text('Record payment'),
                            ),
                        ],
                      ),
                      if (debt.interestRate > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '${debt.interestRate.toStringAsFixed(1)}% interest',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard(
      {required this.label, required this.value, required this.color});
  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: color, fontSize: 12)),
          const SizedBox(height: 4),
          Text(Currency.format(value),
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }
}
