import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_application_2/features/savings_goals/domain/savings_goal.dart';
import 'package:flutter_application_2/features/savings_goals/presentation/providers/savings_goals_providers.dart';

class AddEditGoalScreen extends ConsumerStatefulWidget {
  const AddEditGoalScreen({super.key, this.existing});
  final SavingsGoal? existing;

  @override
  ConsumerState<AddEditGoalScreen> createState() => _AddEditGoalScreenState();
}

class _AddEditGoalScreenState extends ConsumerState<AddEditGoalScreen> {
  final _nameController = TextEditingController();
  final _targetController = TextEditingController();
  final _savedController = TextEditingController();
  DateTime? _targetDate;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final g = widget.existing;
    _targetDate = g?.targetDate;
    if (g != null) {
      _nameController.text = g.name;
      _targetController.text = g.targetAmount.toString();
      _savedController.text = g.savedAmount.toString();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _savedController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate ?? DateTime.now().add(const Duration(days: 180)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _targetDate = picked);
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final target = double.tryParse(_targetController.text.trim()) ?? 0;
    final saved = double.tryParse(_savedController.text.trim()) ?? 0;
    if (name.isEmpty || target <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a name and target amount.')),
      );
      return;
    }
    final notifier = ref.read(savingsGoalsNotifierProvider.notifier);
    if (_isEditing) {
      await notifier.edit(widget.existing!.copyWith(
        name: name,
        targetAmount: target,
        savedAmount: saved,
        targetDate: _targetDate,
        clearTargetDate: _targetDate == null,
        updatedAt: DateTime.now(),
      ));
    } else {
      await notifier.add(SavingsGoal(
        id: const Uuid().v4(),
        name: name,
        targetAmount: target,
        savedAmount: saved,
        targetDate: _targetDate,
      ));
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    await ref
        .read(savingsGoalsNotifierProvider.notifier)
        .delete(widget.existing!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Goal' : 'New Savings Goal'),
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
                labelText: 'Goal name (e.g. Emergency Fund)'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _targetController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
                labelText: 'Target amount', prefixText: '₹ '),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _savedController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
                labelText: 'Already saved', prefixText: '₹ '),
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.flag_outlined),
            title: const Text('Target date (optional)'),
            subtitle: Text(_targetDate == null
                ? 'Not set'
                : '${_targetDate!.day}/${_targetDate!.month}/${_targetDate!.year}'),
            trailing: _targetDate == null
                ? const Icon(Icons.chevron_right)
                : IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(() => _targetDate = null),
                  ),
            onTap: _pickDate,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _save,
            child: Text(_isEditing ? 'Save Changes' : 'Create Goal'),
          ),
        ],
      ),
    );
  }
}
