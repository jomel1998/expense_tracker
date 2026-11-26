import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application_2/core/enums/transaction_type.dart';
import 'package:flutter_application_2/core/theme/app_colors.dart';
import 'package:flutter_application_2/core/utils/currency.dart';
import 'package:flutter_application_2/features/accounts/presentation/accounts_screen.dart';
import 'package:flutter_application_2/features/accounts/presentation/providers/accounts_providers.dart';
import 'package:flutter_application_2/core/utils/date_grouping.dart';
import 'package:flutter_application_2/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter_application_2/features/bills/presentation/bills_screen.dart';
import 'package:flutter_application_2/features/bills/presentation/providers/bills_providers.dart';
import 'package:flutter_application_2/features/budgets/presentation/budgets_screen.dart';
import 'package:flutter_application_2/features/budgets/presentation/providers/budgets_providers.dart';
import 'package:flutter_application_2/features/budgets/presentation/widgets/budget_progress_tile.dart';
import 'package:flutter_application_2/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:flutter_application_2/features/subscriptions/presentation/providers/subscriptions_providers.dart';
import 'package:flutter_application_2/features/transactions/presentation/add_edit_transaction_screen.dart';
import 'package:flutter_application_2/features/transactions/presentation/providers/transactions_providers.dart';
import 'package:flutter_application_2/features/transactions/presentation/widgets/transaction_list_item.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  void _add(BuildContext context, TransactionType type) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddEditTransactionScreen(initialType: type),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final income = ref.watch(monthlyIncomeProvider);
    final expense = ref.watch(monthlyExpenseProvider);
    final balance = ref.watch(netBalanceProvider);
    final todaySpend = ref.watch(todaySpendProvider);
    final recent = ref.watch(recentTransactionsProvider);
    final email = ref.watch(currentUserEmailProvider);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(transactionsNotifierProvider.notifier).refresh(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            SafeArea(
              bottom: false,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Welcome back',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            )),
                        Text(
                          email?.split('@').first ?? 'there',
                          style: theme.textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  CircleAvatar(
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Icon(Icons.person,
                        color: theme.colorScheme.onPrimaryContainer),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _BalanceHeroCard(
              balance: balance,
              income: income,
              expense: expense,
            ),
            const SizedBox(height: 16),
            _TodaySpendCard(amount: todaySpend),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _QuickAction(
                    label: 'Add Expense',
                    icon: Icons.remove_circle_outline,
                    color: AppColors.expense,
                    onTap: () => _add(context, TransactionType.expense),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickAction(
                    label: 'Add Income',
                    icon: Icons.add_circle_outline,
                    color: AppColors.income,
                    onTap: () => _add(context, TransactionType.income),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const _UpcomingSection(),
            const _AccountsSection(),
            const _BudgetsSection(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Recent Transactions',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 4),
            if (recent.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text('No transactions yet.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      )),
                ),
              )
            else
              for (final txn in recent)
                TransactionListItem(transaction: txn),
          ],
        ),
      ),
    );
  }
}

class _BalanceHeroCard extends StatelessWidget {
  const _BalanceHeroCard({
    required this.balance,
    required this.income,
    required this.expense,
  });

  final double balance;
  final double income;
  final double expense;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1F7A54), Color(0xFF2E9E6B), Color(0xFF34B377)],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.seed.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Decorative translucent circles.
          Positioned(
            top: -40,
            right: -30,
            child: _blob(130, 0.12),
          ),
          Positioned(
            bottom: -50,
            right: 40,
            child: _blob(110, 0.08),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Available Balance',
                        style: TextStyle(color: Colors.white70, fontSize: 13)),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'This month',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  Currency.format(balance),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: _HeroStat(
                        label: 'Income',
                        value: income,
                        icon: Icons.south_west,
                      ),
                    ),
                    Container(
                      height: 36,
                      width: 1,
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _HeroStat(
                        label: 'Expense',
                        value: expense,
                        icon: Icons.north_east,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _blob(double size, double alpha) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: alpha),
        ),
      );
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final double value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 16),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
            Text(
              Currency.compact(value),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TodaySpendCard extends StatelessWidget {
  const _TodaySpendCard({required this.amount});
  final double amount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.heroDark,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.today, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Today's Spend",
                  style: TextStyle(color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 2),
              Text(
                Currency.format(amount),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const Spacer(),
          Icon(Icons.trending_up, color: theme.colorScheme.primary),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        TextStyle(color: color, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.onSeeAll});
  final String title;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
        TextButton(onPressed: onSeeAll, child: const Text('See all')),
      ],
    );
  }
}

/// Upcoming bills + subscription renewals (and overdue) on the dashboard.
class _UpcomingSection extends ConsumerWidget {
  const _UpcomingSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bills = ref.watch(upcomingBillsProvider);
    final subs = ref.watch(upcomingSubscriptionsProvider);
    if (bills.isEmpty && subs.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          title: 'Upcoming',
          onSeeAll: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const BillsScreen()),
          ),
        ),
        const SizedBox(height: 4),
        for (final b in bills.take(3))
          _UpcomingTile(
            icon: b.type.icon,
            title: b.name,
            subtitle: 'Bill • due ${DateGrouping.bucketLabel(b.dueDate)}',
            amount: b.amount,
            overdue: b.status.name == 'overdue',
          ),
        for (final s in subs.take(2))
          _UpcomingTile(
            icon: Icons.subscriptions_outlined,
            title: s.name,
            subtitle:
                'Subscription • ${DateGrouping.bucketLabel(s.nextPaymentDate)}',
            amount: s.amount,
            overdue: false,
          ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _UpcomingTile extends StatelessWidget {
  const _UpcomingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.overdue,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final double amount;
  final bool overdue;

  @override
  Widget build(BuildContext context) {
    final color = overdue ? AppColors.expense : AppColors.seed;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.15),
        child: Icon(icon, color: color),
      ),
      title: Text(title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle,
          style: TextStyle(
              color: overdue ? AppColors.expense : null, fontSize: 12)),
      trailing: Text(Currency.format(amount),
          style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}

/// Horizontal strip of account balance cards on the dashboard.
class _AccountsSection extends ConsumerWidget {
  const _AccountsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(accountsListProvider);
    final balances = ref.watch(accountBalancesProvider);
    if (accounts.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          title: 'Accounts',
          onSeeAll: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AccountsScreen()),
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: 96,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: accounts.length,
            separatorBuilder: (_, index) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final a = accounts[i];
              return Container(
                width: 160,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: a.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(a.icon, color: a.color),
                    Text(a.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 13)),
                    Text(Currency.format(balances[a.id] ?? 0),
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

/// Budget alerts + a couple of progress tiles on the dashboard.
class _BudgetsSection extends ConsumerWidget {
  const _BudgetsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progresses = ref.watch(budgetProgressProvider);
    final alerts = ref.watch(budgetAlertsProvider);
    if (progresses.isEmpty) return const SizedBox.shrink();

    final preview = progresses.take(2).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          title: 'Budgets',
          onSeeAll: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const BudgetsScreen()),
          ),
        ),
        if (alerts.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 4),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.expense.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded,
                    color: AppColors.expense, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${alerts.length} budget${alerts.length > 1 ? 's' : ''} need attention',
                    style: const TextStyle(
                        color: AppColors.expense,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        for (final p in preview) BudgetProgressTile(progress: p),
        const SizedBox(height: 24),
      ],
    );
  }
}
