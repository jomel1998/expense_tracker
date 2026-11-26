import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_application_2/features/bills/domain/bill.dart';
import 'package:flutter_application_2/features/bills/presentation/providers/bills_providers.dart';

class AddEditBillScreen extends ConsumerStatefulWidget {
  const AddEditBillScreen({super.key, this.existing});
  final Bill? existing;

  @override
  ConsumerState<AddEditBillScreen> createState() => _AddEditBillScreenState();
}

class _AddEditBillScreenState extends ConsumerState<AddEditBillScreen> {
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  late BillType _type;
  late DateTime _dueDate;
  late bool _isRecurring;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final b = widget.existing;
    _type = b?.type ?? BillType.electricity;
    _dueDate = b?.dueDate ?? DateTime.now().add(const Duration(days: 7));
    _isRecurring = b?.isRecurring ?? true;
    if (b != null) {
      _nameController.text = b.name;
      _amountController.text = b.amount.toString();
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
      initialDate: _dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _dueDate = picked);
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
    final notifier = ref.read(billsNotifierProvider.notifier);
    if (_isEditing) {
      await notifier.edit(widget.existing!.copyWith(
        name: name,
        amount: amount,
        type: _type,
        dueDate: _dueDate,
        isRecurring: _isRecurring,
        updatedAt: DateTime.now(),
      ));
    } else {
      await notifier.add(Bill(
        id: const Uuid().v4(),
        name: name,
        amount: amount,
        type: _type,
        dueDate: _dueDate,
        isRecurring: _isRecurring,
      ));
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    await ref.read(billsNotifierProvider.notifier).delete(widget.existing!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Bill' : 'Add Bill'),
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
            decoration: const InputDecoration(labelText: 'Bill name'),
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
          const Text('Type', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in BillType.values)
                ChoiceChip(
                  avatar: Icon(t.icon, size: 18),
                  label: Text(t.label),
                  selected: _type == t,
                  onSelected: (_) => setState(() => _type = t),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event),
            title: const Text('Due date'),
            subtitle:
                Text('${_dueDate.day}/${_dueDate.month}/${_dueDate.year}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _pickDate,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Recurring monthly'),
            subtitle: const Text('Due date advances after each payment'),
            value: _isRecurring,
            onChanged: (v) => setState(() => _isRecurring = v),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _save,
            child: Text(_isEditing ? 'Save Changes' : 'Add Bill'),
          ),
        ],
      ),
    );
  }
}
