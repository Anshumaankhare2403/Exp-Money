import 'package:exp_money/core/utils/currency_formatter.dart';
import 'package:exp_money/features/budgets/domain/entities/budget_alert_level.dart';
import 'package:exp_money/features/budgets/domain/entities/monthly_budget_summary.dart';
import 'package:flutter/material.dart';

class BudgetAlertBanner extends StatelessWidget {
  const BudgetAlertBanner({
    required this.summary,
    super.key,
  });

  final MonthlyBudgetSummary summary;

  @override
  Widget build(BuildContext context) {
    final triggered = summary.categorySummaries.values
        .where(
          (item) =>
              item.alertLevel == BudgetAlertLevel.warning ||
              item.alertLevel == BudgetAlertLevel.reached ||
              item.alertLevel == BudgetAlertLevel.exceeded,
        )
        .toList(growable: false);

    if (triggered.isEmpty) {
      return const SizedBox.shrink();
    }

    final hasExceeded = triggered.any(
      (item) =>
          item.alertLevel == BudgetAlertLevel.exceeded ||
          item.alertLevel == BudgetAlertLevel.reached,
    );

    final colorScheme = Theme.of(context).colorScheme;
    final containerColor = hasExceeded
        ? colorScheme.errorContainer
        : colorScheme.tertiaryContainer;
    final foregroundColor = hasExceeded
        ? colorScheme.onErrorContainer
        : colorScheme.onTertiaryContainer;

    final message = triggered
        .map((item) {
          final pct = item.utilizationBps ~/ 100;
          return '${item.category.label}: $pct% used';
        })
        .join(' • ');

    return Card(
      color: containerColor,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: <Widget>[
            Icon(
              hasExceeded ? Icons.warning_amber_rounded : Icons.notifications,
              color: foregroundColor,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: foregroundColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CategoryBudgetCard extends StatelessWidget {
  const CategoryBudgetCard({
    required this.summary,
    this.onTap,
    super.key,
  });

  final CategoryBudgetSummary summary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final progress = summary.capCents > 0
        ? (summary.spentCents / summary.capCents).clamp(0.0, 1.0)
        : 0.0;

    final (Color badgeColor, String badgeLabel) = switch (summary.alertLevel) {
      BudgetAlertLevel.unset => (colorScheme.outline, 'No cap'),
      BudgetAlertLevel.normal => (colorScheme.primary, 'On track'),
      BudgetAlertLevel.warning => (colorScheme.tertiary, 'Near cap'),
      BudgetAlertLevel.reached => (colorScheme.error, 'Cap reached'),
      BudgetAlertLevel.exceeded => (colorScheme.error, 'Over cap'),
    };

    return Card.outlined(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    summary.category.label,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badgeLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: badgeColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    'Spent: ${CurrencyFormatter.formatMinorUnits(summary.spentCents)}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  Text(
                    summary.capCents > 0
                        ? 'Cap: ${CurrencyFormatter.formatMinorUnits(summary.capCents)}'
                        : 'Tap Budgets to set cap',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              if (summary.capCents > 0) ...<Widget>[
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress,
                  color: badgeColor,
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(999),
                ),
                const SizedBox(height: 6),
                Text(
                  summary.remainingCents >= 0
                      ? 'Remaining: ${CurrencyFormatter.formatMinorUnits(summary.remainingCents)}'
                      : 'Exceeded by ${CurrencyFormatter.formatMinorUnits(summary.remainingCents.abs())}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: summary.remainingCents < 0
                        ? colorScheme.error
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
