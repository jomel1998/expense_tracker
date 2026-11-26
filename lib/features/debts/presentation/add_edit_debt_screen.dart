import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_application_2/features/debts/domain/debt.dart';
import 'package:flutter_application_2/features/debts/presentation/providers/debts_providers.dart';

class AddEditDebtScreen extends ConsumerStatefulWidget {
  const AddEditDebtScreen({super.key, this.existing});
  final Debt? existing;

  @override
  ConsumerState<AddEditDebtScreen> createState() => _AddEditDebtScreenState();
}

class _AddEditDebtScreenState extends ConsumerState<AddEditDebtScreen> {
  final _nameController = TextEditingController();
  final _principalController = TextEditingController();
  final _outstandingController = TextEditingController();
  final _rateController = TextEditingController();
  late DebtDirection _direction;
  DateTime? _dueDate;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final d = widget.existing;
    _direction = d?.direction ?? DebtDirection.iOwe;
    _dueDate = d?.dueDate;
    if (d != null) {
      _nameController.text = d.counterparty;
      _principalController.text = d.principal.toString();
      _outstandingController.text = d.outstanding.toString();
      _rateController.text = d.interestRate.toString();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _principalController.dispose();
    _outstandingController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime(2015),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final principal = double.tryParse(_principalController.text.trim()) ?? 0;
    final outstanding =
        double.tryParse(_outstandingController.text.trim()) ?? principal;
    final rate = double.tryParse(_rateController.text.trim()) ?? 0;
    if (name.isEmpty || principal <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a name and amount.')),
      );
      return;
    }
    final notifier = ref.read(debtsNotifierProvider.notifier);
    if (_isEditing) {
      await notifier.edit(widget.existing!.copyWith(
        counterparty: name,
        direction: _direction,
        principal: principal,
        outstanding: outstanding,
        interestRate: rate,
        dueDate: _dueDate,
        clearDueDate: _dueDate == null,
        updatedAt: DateTime.now(),
      ));
    } else {
      await notifier.add(Debt(
        id: const Uuid().v4(),
        counterparty: name,
        direction: _direction,
        principal: principal,
        outstanding: outstanding,
        interestRate: rate,
        dueDate: _dueDate,
      ));
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    await ref.read(debtsNotifierProvider.notifier).delete(widget.existing!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Debt' : 'Add Debt / Loan'),
        actions: [
          if (_isEditing)
            IconButton(
                onPressed: _delete, icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<DebtDirection>(
            segments: const [
              ButtonSegment(
                  value: DebtDirection.iOwe, label: Text('I Owe')),
              ButtonSegment(
                  value: DebtDirection.owedToMe, label: Text('Owed to Me')),
            ],
            selected: {_direction},
            onSelectionChanged: (s) => setState(() => _direction = s.first),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            decoration:
                const InputDecoration(labelText: 'Person / lender name'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _principalController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
                labelText: 'Principal amount', prefixText: '₹ '),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _outstandingController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
                labelText: 'Outstanding balance', prefixText: '₹ '),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _rateController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
                labelText: 'Interest rate (optional)', suffixText: '%'),
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_outlined),
            title: const Text('Due date (optional)'),
            subtitle: Text(_dueDate == null
                ? 'Not set'
                : '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}'),
            trailing: _dueDate == null
                ? const Icon(Icons.chevron_right)
                : IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(() => _dueDate = null),
                  ),
            onTap: _pickDate,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _save,
            child: Text(_isEditing ? 'Save Changes' : 'Add'),
          ),
        ],
      ),
    );
  }
}
