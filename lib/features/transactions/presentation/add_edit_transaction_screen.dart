import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_application_2/core/constants/app_categories.dart';
import 'package:flutter_application_2/core/constants/payment_methods.dart';
import 'package:flutter_application_2/core/enums/transaction_type.dart';
import 'package:flutter_application_2/features/accounts/domain/account.dart';
import 'package:flutter_application_2/features/accounts/presentation/providers/accounts_providers.dart';
import 'package:flutter_application_2/features/transactions/domain/transaction.dart';
import 'package:flutter_application_2/features/transactions/presentation/providers/transactions_providers.dart';
import 'package:flutter_application_2/features/transactions/presentation/widgets/category_picker.dart';

/// Add a new transaction, or edit an existing one when [existing] is provided.
class AddEditTransactionScreen extends ConsumerStatefulWidget {
  const AddEditTransactionScreen({
    super.key,
    this.existing,
    this.initialType = TransactionType.expense,
  });

  final Transaction? existing;
  final TransactionType initialType;

  @override
  ConsumerState<AddEditTransactionScreen> createState() =>
      _AddEditTransactionScreenState();
}

class _AddEditTransactionScreenState
    extends ConsumerState<AddEditTransactionScreen> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  late TransactionType _type;
  late String _categoryId;
  late PaymentMethod _paymentMethod;
  late DateTime _date;
  String? _accountId;
  String? _transferAccountId;

  bool get _isEditing => widget.existing != null;
  bool get _isTransfer => _type == TransactionType.transfer;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _type = e?.type ?? widget.initialType;
    _paymentMethod = e?.paymentMethod ?? PaymentMethod.cash;
    _date = e?.date ?? DateTime.now();
    _categoryId = e?.categoryId ?? _defaultCategoryForType();
    _accountId = e?.accountId;
    _transferAccountId = e?.transferAccountId;
    if (e != null) {
      _titleController.text = e.title;
      _amountController.text = e.amount.toString();
      _noteController.text = e.note ?? '';
    }
  }

  String _defaultCategoryForType() {
    if (_type.isIncome) return 'income';
    if (_type == TransactionType.transfer) return 'transfer';
    return AppCategories.forExpense().first.id;
  }

  List<AppCategory> get _categories =>
      _type.isIncome ? [AppCategories.byId('income')] : AppCategories.forExpense();

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _setType(TransactionType type) {
    setState(() {
      _type = type;
      _categoryId = _defaultCategoryForType();
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2015),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_date),
    );
    setState(() {
      _date = DateTime(picked.year, picked.month, picked.day,
          time?.hour ?? _date.hour, time?.minute ?? _date.minute);
    });
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    if (amount <= 0) {
      _toast('Enter a valid amount.');
      return;
    }

    if (_isTransfer) {
      if (_accountId == null || _transferAccountId == null) {
        _toast('Choose both accounts for the transfer.');
        return;
      }
      if (_accountId == _transferAccountId) {
        _toast('Transfer accounts must be different.');
        return;
      }
    }

    final title = _titleController.text.trim().isEmpty
        ? (_isTransfer ? 'Transfer' : _categoryTitle())
        : _titleController.text.trim();
    final note = _noteController.text.trim();
    final notifier = ref.read(transactionsNotifierProvider.notifier);

    if (_isEditing) {
      final updated = widget.existing!.copyWith(
        type: _type,
        title: title,
        amount: amount,
        date: _date,
        categoryId: _categoryId,
        paymentMethod: _paymentMethod,
        note: note.isEmpty ? null : note,
        accountId: _accountId,
        transferAccountId: _isTransfer ? _transferAccountId : null,
        updatedAt: DateTime.now(),
      );
      await notifier.edit(updated);
    } else {
      final txn = Transaction(
        id: const Uuid().v4(),
        type: _type,
        title: title,
        amount: amount,
        date: _date,
        categoryId: _categoryId,
        paymentMethod: _paymentMethod,
        note: note.isEmpty ? null : note,
        accountId: _accountId,
        transferAccountId: _isTransfer ? _transferAccountId : null,
      );
      await notifier.add(txn);
    }
    if (mounted) Navigator.of(context).pop();
  }

  String _categoryTitle() => AppCategories.byId(_categoryId).name;

  void _toast(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsListProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Transaction' : 'Add Transaction'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<TransactionType>(
            segments: const [
              ButtonSegment(
                  value: TransactionType.expense,
                  label: Text('Expense'),
                  icon: Icon(Icons.south_west)),
              ButtonSegment(
                  value: TransactionType.income,
                  label: Text('Income'),
                  icon: Icon(Icons.north_east)),
              ButtonSegment(
                  value: TransactionType.transfer,
                  label: Text('Transfer'),
                  icon: Icon(Icons.swap_horiz)),
            ],
            selected: {_type},
            onSelectionChanged: (s) => _setType(s.first),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _amountController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
                labelText: 'Amount', prefixText: '₹ '),
          ),
          const SizedBox(height: 12),
          if (!_isTransfer) ...[
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 20),
            _label('Category'),
            const SizedBox(height: 8),
            CategoryPicker(
              categories: _categories,
              selectedId: _categoryId,
              onSelected: (id) => setState(() => _categoryId = id),
            ),
            const SizedBox(height: 20),
            _label('Payment method'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final m in PaymentMethod.values)
                  ChoiceChip(
                    avatar: Icon(m.icon, size: 18),
                    label: Text(m.label),
                    selected: _paymentMethod == m,
                    onSelected: (_) => setState(() => _paymentMethod = m),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            _accountDropdown(
              label: 'Account (optional)',
              value: _accountId,
              accounts: accounts,
              allowNone: true,
              onChanged: (v) => setState(() => _accountId = v),
            ),
          ] else ...[
            const SizedBox(height: 8),
            _accountDropdown(
              label: 'From account',
              value: _accountId,
              accounts: accounts,
              allowNone: false,
              onChanged: (v) => setState(() => _accountId = v),
            ),
            const SizedBox(height: 12),
            _accountDropdown(
              label: 'To account',
              value: _transferAccountId,
              accounts: accounts,
              allowNone: false,
              onChanged: (v) => setState(() => _transferAccountId = v),
            ),
            if (accounts.length < 2)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Add at least two accounts to make a transfer.',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
          const SizedBox(height: 20),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.calendar_today_outlined),
            title: const Text('Date & time'),
            subtitle: Text(
                '${_date.day}/${_date.month}/${_date.year} • ${TimeOfDay.fromDateTime(_date).format(context)}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _pickDate,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteController,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Note (optional)'),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _save,
            child: Text(_isEditing ? 'Save Changes' : 'Add Transaction'),
          ),
        ],
      ),
    );
  }

  Widget _accountDropdown({
    required String label,
    required String? value,
    required List<Account> accounts,
    required bool allowNone,
    required ValueChanged<String?> onChanged,
  }) {
    // Guard against a stale id that no longer exists.
    final validValue =
        accounts.any((a) => a.id == value) ? value : null;
    return DropdownButtonFormField<String?>(
      initialValue: validValue,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        if (allowNone)
          const DropdownMenuItem(value: null, child: Text('None')),
        for (final a in accounts)
          DropdownMenuItem(
            value: a.id,
            child: Row(
              children: [
                Icon(a.icon, size: 18, color: a.color),
                const SizedBox(width: 8),
                Text(a.name),
              ],
            ),
          ),
      ],
      onChanged: onChanged,
    );
  }

  Widget _label(String text) => Align(
        alignment: Alignment.centerLeft,
        child: Text(text,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.w700)),
      );
}
