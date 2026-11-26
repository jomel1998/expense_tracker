import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_application_2/core/constants/app_categories.dart';
import 'package:flutter_application_2/features/subscriptions/domain/subscription.dart';
import 'package:flutter_application_2/features/subscriptions/presentation/providers/subscriptions_providers.dart';
import 'package:flutter_application_2/features/transactions/presentation/widgets/category_picker.dart';

class AddEditSubscriptionScreen extends ConsumerStatefulWidget {
  const AddEditSubscriptionScreen({super.key, this.existing});
  final Subscription? existing;

  @override
  ConsumerState<AddEditSubscriptionScreen> createState() =>
      _AddEditSubscriptionScreenState();
}

class _AddEditSubscriptionScreenState
    extends ConsumerState<AddEditSubscriptionScreen> {
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  late BillingCycle _cycle;
  late String _categoryId;
  late DateTime _nextDate;
  late bool _isActive;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final s = widget.existing;
    _cycle = s?.cycle ?? BillingCycle.monthly;
    _categoryId = s?.categoryId ?? 'entertainment';
    _nextDate = s?.nextPaymentDate ?? DateTime.now().add(const Duration(days: 30));
    _isActive = s?.isActive ?? true;
    if (s != null) {
      _nameController.text = s.name;
      _amountController.text = s.amount.toString();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _nextDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _nextDate = picked);
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    if (name.isEmpty || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a name and valid amount.')),
      );
      return;
    }
    final notifier = ref.read(subscriptionsNotifierProvider.notifier);
    if (_isEditing) {
      await notifier.edit(widget.existing!.copyWith(
        name: name,
        amount: amount,
        cycle: _cycle,
        categoryId: _categoryId,
        nextPaymentDate: _nextDate,
        isActive: _isActive,
        updatedAt: DateTime.now(),
      ));
    } else {
      await notifier.add(Subscription(
        id: const Uuid().v4(),
        name: name,
        amount: amount,
        cycle: _cycle,
        categoryId: _categoryId,
        nextPaymentDate: _nextDate,
        isActive: _isActive,
      ));
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    await ref
        .read(subscriptionsNotifierProvider.notifier)
        .delete(widget.existing!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Subscription' : 'Add Subscription'),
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
            controller: _nameController,
            decoration: const InputDecoration(
                labelText: 'Name (e.g. Netflix, Spotify)'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amountController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration:
                const InputDecoration(labelText: 'Amount', prefixText: '₹ '),
          ),
          const SizedBox(height: 20),
          SegmentedButton<BillingCycle>(
            segments: const [
              ButtonSegment(
                  value: BillingCycle.monthly, label: Text('Monthly')),
              ButtonSegment(value: BillingCycle.yearly, label: Text('Yearly')),
            ],
            selected: {_cycle},
            onSelectionChanged: (s) => setState(() => _cycle = s.first),
          ),
          const SizedBox(height: 20),
          const Text('Category',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          CategoryPicker(
            categories: AppCategories.forExpense(),
            selectedId: _categoryId,
            onSelected: (id) => setState(() => _categoryId = id),
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_repeat),
            title: const Text('Next payment'),
            subtitle: Text(
                '${_nextDate.day}/${_nextDate.month}/${_nextDate.year}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _pickDate,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Active'),
            subtitle: Text(_isActive ? 'Currently subscribed' : 'Cancelled'),
            value: _isActive,
            onChanged: (v) => setState(() => _isActive = v),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _save,
            child: Text(_isEditing ? 'Save Changes' : 'Add Subscription'),
          ),
        ],
      ),
    );
  }
}
