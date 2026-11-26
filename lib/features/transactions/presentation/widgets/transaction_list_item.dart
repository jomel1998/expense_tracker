import 'package:flutter/material.dart';
import 'package:flutter_application_2/core/constants/app_categories.dart';
import 'package:flutter_application_2/core/theme/app_colors.dart';
import 'package:flutter_application_2/core/utils/currency.dart';
import 'package:flutter_application_2/core/utils/date_grouping.dart';
import 'package:flutter_application_2/features/transactions/domain/transaction.dart';

/// A single transaction row: category icon, title + method/time, signed amount.
class TransactionListItem extends StatelessWidget {
  const TransactionListItem({
    super.key,
    required this.transaction,
    this.onTap,
    this.onDelete,
  });

  final Transaction transaction;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final category = AppCategories.byId(transaction.categoryId);
    final isIncome = transaction.isIncome;
    final amountColor = isIncome ? AppColors.income : AppColors.expense;

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      leading: CircleAvatar(
        radius: 22,
        backgroundColor: category.color.withValues(alpha: 0.15),
        child: Icon(category.icon, color: category.color, size: 22),
      ),
      title: Text(
        transaction.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '${category.name} • ${transaction.paymentMethod.label} • ${DateGrouping.time(transaction.date)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: Text(
        Currency.signed(transaction.amount, isIncome: isIncome),
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: amountColor,
          fontSize: 15,
        ),
      ),
    );
  }
}
