import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_application_2/core/constants/app_categories.dart';
import 'package:flutter_application_2/features/budgets/domain/budget.dart';
import 'package:flutter_application_2/features/budgets/presentation/providers/budgets_providers.dart';

class AddEditBudgetScreen extends ConsumerStatefulWidget {
  const AddEditBudgetScreen({super.key, this.existing});

  final Budget? existing;

  @override
  ConsumerState<AddEditBudgetScreen> createState() =>
      _AddEditBudgetScreenState();
}

class _AddEditBudgetScreenState extends ConsumerState<AddEditBudgetScreen> {
  final _amountController = TextEditingController();
  late BudgetPeriod _period;

  /// null = overall budget.
  String? _categoryId;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final b = widget.existing;
    _period = b?.period ?? BudgetPeriod.monthly;
    _categoryId = b?.categoryId;
    if (b != null) _amountController.text = b.amount.toString();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid budget amount.')),
      );
      return;
    }
    final notifier = ref.read(budgetsNotifierProvider.notifier);
    if (_isEditing) {
      await notifier.edit(widget.existing!.copyWith(
        categoryId: _categoryId,
        clearCategory: _categoryId == null,
        period: _period,
        amount: amount,
        updatedAt: DateTime.now(),
      ));
    } else {
      await notifier.add(Budget(
        id: const Uuid().v4(),
        categoryId: _categoryId,
        period: _period,
        amount: amount,
      ));
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    await ref.read(budgetsNotifierProvider.notifier).delete(widget.existing!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Budget' : 'Add Budget'),
        actions: [
          if (_isEditing)
            IconButton(
                onPressed: _delete, icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _amountController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Budget amount',
              prefixText: '₹ ',
            ),
          ),
          const SizedBox(height: 20),
          Text('Period',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          SegmentedButton<BudgetPeriod>(
            segments: const [
              ButtonSegment(
                  value: BudgetPeriod.monthly, label: Text('Monthly')),
              ButtonSegment(
                  value: BudgetPeriod.weekly, label: Text('Weekly')),
            ],
            selected: {_period},
            onSelectionChanged: (s) => setState(() => _period = s.first),
          ),
          const SizedBox(height: 20),
          Text('Applies to',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('All expenses'),
                selected: _categoryId == null,
                onSelected: (_) => setState(() => _categoryId = null),
              ),
              for (final c in AppCategories.forExpense())
                ChoiceChip(
                  avatar: Icon(c.icon,
                      size: 18,
                      color: _categoryId == c.id ? Colors.white : c.color),
                  label: Text(c.name),
                  selected: _categoryId == c.id,
                  selectedColor: c.color,
                  labelStyle: TextStyle(
                    color: _categoryId == c.id
                        ? Colors.white
                        : theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => setState(() => _categoryId = c.id),
                ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _save,
            child: Text(_isEditing ? 'Save Changes' : 'Add Budget'),
          ),
        ],
      ),
    );
  }
}
