import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application_2/core/constants/app_categories.dart';
import 'package:flutter_application_2/core/theme/app_colors.dart';
import 'package:flutter_application_2/core/utils/currency.dart';
import 'package:flutter_application_2/core/utils/date_grouping.dart';
import 'package:flutter_application_2/features/subscriptions/presentation/add_edit_subscription_screen.dart';
import 'package:flutter_application_2/features/subscriptions/presentation/providers/subscriptions_providers.dart';

class SubscriptionsScreen extends ConsumerWidget {
  const SubscriptionsScreen({super.key});

  void _addEdit(BuildContext context, {existing}) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => AddEditSubscriptionScreen(existing: existing),
    ));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final subs = ref.watch(subscriptionsListProvider);
    final monthly = ref.watch(monthlySubscriptionCostProvider);
    final annual = ref.watch(annualSubscriptionCostProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Subscriptions')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addEdit(context),
        icon: const Icon(Icons.add),
        label: const Text('Subscription'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Row(
            children: [
              Expanded(
                child: _CostCard(label: 'Per month', value: monthly),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CostCard(label: 'Per year', value: annual),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (subs.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text('No subscriptions yet.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    )),
              ),
            )
          else
            for (final s in subs)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  onTap: () => _addEdit(context, existing: s),
                  leading: CircleAvatar(
                    backgroundColor: AppCategories.byId(s.categoryId)
                        .color
                        .withValues(alpha: 0.15),
                    child: Icon(AppCategories.byId(s.categoryId).icon,
                        color: AppCategories.byId(s.categoryId).color),
                  ),
                  title: Text(s.name,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(s.isActive
                      ? '${s.cycle.label} • next ${DateGrouping.bucketLabel(s.nextPaymentDate)}'
                      : 'Cancelled'),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(Currency.format(s.amount),
                          style:
                              const TextStyle(fontWeight: FontWeight.w700)),
                      if (!s.isActive)
                        Text('Inactive',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            )),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _CostCard extends StatelessWidget {
  const _CostCard({required this.label, required this.value});
  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.seed.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 12)),
          const SizedBox(height: 4),
          Text(Currency.format(value),
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
