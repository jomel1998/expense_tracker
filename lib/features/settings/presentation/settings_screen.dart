import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application_2/features/accounts/presentation/accounts_screen.dart';
import 'package:flutter_application_2/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter_application_2/features/bills/presentation/bills_screen.dart';
import 'package:flutter_application_2/features/budgets/presentation/budgets_screen.dart';
import 'package:flutter_application_2/features/debts/presentation/debts_screen.dart';
import 'package:flutter_application_2/features/reports/presentation/reports_screen.dart';
import 'package:flutter_application_2/features/savings_goals/presentation/savings_goals_screen.dart';
import 'package:flutter_application_2/features/settings/presentation/providers/theme_providers.dart';
import 'package:flutter_application_2/features/subscriptions/presentation/subscriptions_screen.dart';
import 'package:flutter_application_2/features/transactions/presentation/providers/transactions_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You can sign back in anytime.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Sign out')),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(authRepositoryProvider).signOut();
  }

  Widget _hubTile(
      BuildContext context, IconData icon, String title, Widget screen) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => screen)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final email = ref.watch(currentUserEmailProvider);
    final themeMode = ref.watch(themeModeProvider);
    final syncing = ref.watch(syncingProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Icon(Icons.person,
                    size: 30, color: theme.colorScheme.onPrimaryContainer),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(email ?? 'Signed in',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    Text(
                      syncing ? 'Syncing…' : 'All changes synced',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Appearance',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                  value: ThemeMode.system,
                  label: Text('System'),
                  icon: Icon(Icons.brightness_auto)),
              ButtonSegment(
                  value: ThemeMode.light,
                  label: Text('Light'),
                  icon: Icon(Icons.light_mode)),
              ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text('Dark'),
                  icon: Icon(Icons.dark_mode)),
            ],
            selected: {themeMode},
            onSelectionChanged: (s) =>
                ref.read(themeModeProvider.notifier).setThemeMode(s.first),
          ),
          const SizedBox(height: 24),
          Text('Manage',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                _hubTile(context, Icons.account_balance_wallet_outlined,
                    'Accounts', const AccountsScreen()),
                const Divider(height: 1),
                _hubTile(context, Icons.pie_chart_outline, 'Budgets',
                    const BudgetsScreen()),
                const Divider(height: 1),
                _hubTile(context, Icons.subscriptions_outlined,
                    'Subscriptions', const SubscriptionsScreen()),
                const Divider(height: 1),
                _hubTile(context, Icons.savings_outlined, 'Savings Goals',
                    const SavingsGoalsScreen()),
                const Divider(height: 1),
                _hubTile(context, Icons.receipt_long_outlined,
                    'Bills & Reminders', const BillsScreen()),
                const Divider(height: 1),
                _hubTile(context, Icons.handshake_outlined, 'Debts & Loans',
                    const DebtsScreen()),
                const Divider(height: 1),
                _hubTile(context, Icons.assessment_outlined,
                    'Reports & Export', const ReportsScreen()),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.sync),
                  title: const Text('Sync now'),
                  trailing: syncing
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.chevron_right),
                  onTap: () => ref
                      .read(transactionsNotifierProvider.notifier)
                      .refresh(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.logout, color: theme.colorScheme.error),
                  title: Text('Sign out',
                      style: TextStyle(color: theme.colorScheme.error)),
                  onTap: () => _signOut(context, ref),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
