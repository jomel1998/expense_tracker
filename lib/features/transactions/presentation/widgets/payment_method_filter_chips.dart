import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application_2/core/constants/payment_methods.dart';
import 'package:flutter_application_2/features/transactions/presentation/providers/transaction_filter_providers.dart';

/// All / Cash / Card / Bank / UPI selector row.
class PaymentMethodFilterChips extends ConsumerWidget {
  const PaymentMethodFilterChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(paymentMethodFilterProvider);

    Widget chip(String label, PaymentMethod? method) {
      final isSelected = selected == method;
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: isSelected,
          onSelected: (_) =>
              ref.read(paymentMethodFilterProvider.notifier).state = method,
        ),
      );
    }

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          chip('All', null),
          for (final m in PaymentMethod.values) chip(m.label, m),
        ],
      ),
    );
  }
}
