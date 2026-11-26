import 'package:flutter/material.dart';
import 'package:flutter_application_2/core/constants/app_categories.dart';
import 'package:flutter_application_2/core/theme/app_colors.dart';
import 'package:flutter_application_2/core/utils/currency.dart';
import 'package:flutter_application_2/features/budgets/presentation/providers/budgets_providers.dart';

/// Reusable budget row: title, spent/limit, colored progress bar, status note.
class BudgetProgressTile extends StatelessWidget {
  const BudgetProgressTile({super.key, required this.progress, this.onTap});

  final BudgetProgress progress;
  final VoidCallback? onTap;

  Color _statusColor() {
    switch (progress.status) {
      case BudgetStatus.exceeded:
        return AppColors.expense;
      case BudgetStatus.warning:
        return const Color(0xFFE8833A);
      case BudgetStatus.ok:
        return AppColors.income;
    }
  }

  String _title() {
    final b = progress.budget;
    final scope =
        b.isOverall ? 'All expenses' : AppCategories.byId(b.categoryId).name;
    return '$scope • ${b.period.label}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _statusColor();
    final fraction = progress.fraction.clamp(0.0, 1.0);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(_title(),
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
                Text(
                  '${Currency.format(progress.spent)} / ${Currency.format(progress.limit)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 8,
                backgroundColor: color.withValues(alpha: 0.12),
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                if (progress.status != BudgetStatus.ok) ...[
                  Icon(
                    progress.status == BudgetStatus.exceeded
                        ? Icons.error_outline
                        : Icons.warning_amber_rounded,
                    size: 14,
                    color: color,
                  ),
                  const SizedBox(width: 4),
                ],
                Text(
                  progress.remaining >= 0
                      ? '${Currency.format(progress.remaining)} left'
                      : '${Currency.format(-progress.remaining)} over',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
