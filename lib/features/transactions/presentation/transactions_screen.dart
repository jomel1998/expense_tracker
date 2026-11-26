import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application_2/core/utils/currency.dart';
import 'package:flutter_application_2/features/transactions/domain/transaction.dart';
import 'package:flutter_application_2/features/transactions/presentation/add_edit_transaction_screen.dart';
import 'package:flutter_application_2/features/transactions/presentation/providers/transaction_filter_providers.dart';
import 'package:flutter_application_2/features/transactions/presentation/providers/transactions_providers.dart';
import 'package:flutter_application_2/features/transactions/presentation/widgets/payment_method_filter_chips.dart';
import 'package:flutter_application_2/features/transactions/presentation/widgets/transaction_list_item.dart';

class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  Future<void> _edit(BuildContext context, Transaction txn) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddEditTransactionScreen(existing: txn),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final groups = ref.watch(groupedTransactionsProvider);
    final isLoading = ref.watch(transactionsNotifierProvider).isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(transactionsNotifierProvider.notifier).refresh(),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: SearchBar(
                  hintText: 'Search transactions',
                  leading: const Icon(Icons.search),
                  onChanged: (v) =>
                      ref.read(searchQueryProvider.notifier).state = v,
                ),
              ),
            ),
            const SliverToBoxAdapter(child: PaymentMethodFilterChips()),
            const SliverToBoxAdapter(child: SizedBox(height: 8)),
            if (groups.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptyState(isLoading: isLoading),
              )
            else
              for (final group in groups) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          group.label,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          Currency.format(group.total.abs()),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverList.builder(
                  itemCount: group.items.length,
                  itemBuilder: (context, i) {
                    final txn = group.items[i];
                    return Dismissible(
                      key: ValueKey(txn.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24),
                        color: theme.colorScheme.errorContainer,
                        child: Icon(Icons.delete,
                            color: theme.colorScheme.onErrorContainer),
                      ),
                      onDismissed: (_) => ref
                          .read(transactionsNotifierProvider.notifier)
                          .delete(txn.id),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: TransactionListItem(
                          transaction: txn,
                          onTap: () => _edit(context, txn),
                        ),
                      ),
                    );
                  },
                ),
              ],
            const SliverToBoxAdapter(child: SizedBox(height: 96)),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.isLoading});
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.receipt_long_outlined,
              size: 64, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(height: 12),
          Text('No transactions found',
              style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text('Tap + to add your first one.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              )),
        ],
      ),
    );
  }
}
