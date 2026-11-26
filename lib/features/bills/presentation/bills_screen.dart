import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application_2/core/theme/app_colors.dart';
import 'package:flutter_application_2/core/utils/currency.dart';
import 'package:flutter_application_2/core/utils/date_grouping.dart';
import 'package:flutter_application_2/features/bills/domain/bill.dart';
import 'package:flutter_application_2/features/bills/presentation/add_edit_bill_screen.dart';
import 'package:flutter_application_2/features/bills/presentation/providers/bills_providers.dart';

class BillsScreen extends ConsumerWidget {
  const BillsScreen({super.key});

  void _addEdit(BuildContext context, {existing}) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => AddEditBillScreen(existing: existing),
    ));
  }

  Color _statusColor(BillStatus status) {
    switch (status) {
      case BillStatus.overdue:
        return AppColors.expense;
      case BillStatus.dueSoon:
        return const Color(0xFFE8833A);
      case BillStatus.upcoming:
        return AppColors.seed;
      case BillStatus.paid:
        return AppColors.income;
    }
  }

  String _statusLabel(Bill bill) {
    switch (bill.status) {
      case BillStatus.overdue:
        return 'Overdue • due ${DateGrouping.bucketLabel(bill.dueDate)}';
      case BillStatus.dueSoon:
        return 'Due ${DateGrouping.bucketLabel(bill.dueDate)}';
      case BillStatus.upcoming:
        return 'Due ${bill.dueDate.day}/${bill.dueDate.month}/${bill.dueDate.year}';
      case BillStatus.paid:
        return 'Paid';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final bills = ref.watch(billsListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Bills & Reminders')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addEdit(context),
        icon: const Icon(Icons.add),
        label: const Text('Bill'),
      ),
      body: bills.isEmpty
          ? Center(
              child: Text('No bills yet.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  )),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                for (final bill in bills)
                  Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      onTap: () => _addEdit(context, existing: bill),
                      leading: CircleAvatar(
                        backgroundColor:
                            _statusColor(bill.status).withValues(alpha: 0.15),
                        child: Icon(bill.type.icon,
                            color: _statusColor(bill.status)),
                      ),
                      title: Text(bill.name,
                          style:
                              const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                        _statusLabel(bill),
                        style: TextStyle(color: _statusColor(bill.status)),
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(Currency.format(bill.amount),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700)),
                          if (bill.status != BillStatus.paid)
                            TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(0, 0),
                                tapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                              ),
                              onPressed: () => ref
                                  .read(billsNotifierProvider.notifier)
                                  .markPaid(bill),
                              child: const Text('Mark paid'),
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
