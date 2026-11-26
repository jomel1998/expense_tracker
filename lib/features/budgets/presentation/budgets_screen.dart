import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application_2/features/budgets/presentation/add_edit_budget_screen.dart';
import 'package:flutter_application_2/features/budgets/presentation/providers/budgets_providers.dart';
import 'package:flutter_application_2/features/budgets/presentation/widgets/budget_progress_tile.dart';

class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  void _addEdit(BuildContext context, {existing}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddEditBudgetScreen(existing: existing),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final progresses = ref.watch(budgetProgressProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Budgets')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addEdit(context),
        icon: const Icon(Icons.add),
        label: const Text('Budget'),
      ),
      body: progresses.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.pie_chart_outline,
                      size: 56, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(height: 12),
                  Text('No budgets yet', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text('Set monthly or weekly limits to stay on track.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      )),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                for (final progress in progresses)
                  Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      child: BudgetProgressTile(
                        progress: progress,
                        onTap: () =>
                            _addEdit(context, existing: progress.budget),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
