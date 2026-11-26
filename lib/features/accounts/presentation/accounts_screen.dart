import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application_2/core/theme/app_colors.dart';
import 'package:flutter_application_2/core/utils/currency.dart';
import 'package:flutter_application_2/features/accounts/domain/account.dart';
import 'package:flutter_application_2/features/accounts/presentation/add_edit_account_screen.dart';
import 'package:flutter_application_2/features/accounts/presentation/providers/accounts_providers.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  void _addEdit(BuildContext context, {Account? existing}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddEditAccountScreen(existing: existing),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final accounts = ref.watch(accountsListProvider);
    final balances = ref.watch(accountBalancesProvider);
    final netWorth = ref.watch(netWorthProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Accounts')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addEdit(context),
        icon: const Icon(Icons.add),
        label: const Text('Account'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.seed, Color(0xFF2E9E6B)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Net Worth',
                    style: TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 6),
                Text(
                  Currency.format(netWorth),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (accounts.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.account_balance_wallet_outlined,
                        size: 56, color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(height: 12),
                    Text('No accounts yet',
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text('Add cash, bank, cards and wallets to track balances.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        )),
                  ],
                ),
              ),
            )
          else
            for (final account in accounts)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  onTap: () => _addEdit(context, existing: account),
                  leading: CircleAvatar(
                    backgroundColor: account.color.withValues(alpha: 0.15),
                    child: Icon(account.icon, color: account.color),
                  ),
                  title: Text(account.name,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(account.type.label),
                  trailing: Text(
                    Currency.format(balances[account.id] ?? 0),
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
