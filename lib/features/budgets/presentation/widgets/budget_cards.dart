import 'package:exp_money/core/theme/app_theme.dart';
import 'package:exp_money/core/utils/currency_formatter.dart';
import 'package:exp_money/core/widgets/category_visuals.dart';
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

    final overallTriggered = summary.hasOverallAlert;
    if (triggered.isEmpty && !overallTriggered) {
      return const SizedBox.shrink();
    }

    final hasExceeded =
        (overallTriggered &&
            (summary.overallAlertLevel == BudgetAlertLevel.exceeded ||
                summary.overallAlertLevel == BudgetAlertLevel.reached)) ||
        triggered.any(
          (item) =>
              item.alertLevel == BudgetAlertLevel.exceeded ||
              item.alertLevel == BudgetAlertLevel.reached,
        );

    final brand = context.brandColors;
    final containerColor = hasExceeded
        ? brand.dangerContainer
        : brand.warningContainer;
    final accentColor = hasExceeded ? brand.dangerAccent : brand.warningAccent;

    final parts = <String>[
      if (overallTriggered)
        'Monthly Budget at ${summary.overallUtilizationBps ~/ 100}%',
      ...triggered.map((item) {
        final pct = item.utilizationBps ~/ 100;
        return '${item.category.label} at $pct%';
      }),
    ];
    final message = parts.join('  •  ');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accentColor.withValues(alpha: 0.32)),
      ),
      child: Row(
        children: <Widget>[
          CircleAvatar(
            radius: 16,
            backgroundColor: accentColor.withValues(alpha: 0.16),
            child: Icon(
              hasExceeded
                  ? Icons.warning_amber_rounded
                  : Icons.notifications_active_outlined,
              size: 18,
              color: accentColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  hasExceeded
                      ? 'Budget limit reached'
                      : 'Approaching budget cap',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: accentColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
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
    final brand = context.brandColors;
    final (Color catAccent, Color catContainer) = brand.colorsForCategory(
      summary.category,
    );

    final iconData = CategoryVisuals.iconForExpenseCategory(summary.category);

    final progress = summary.capCents > 0
        ? (summary.spentCents / summary.capCents).clamp(0.0, 1.0)
        : 0.0;

    final (
      Color badgeColor,
      Color badgeBg,
      String badgeLabel,
    ) = switch (summary.alertLevel) {
      BudgetAlertLevel.unset => (
        theme.colorScheme.onSurfaceVariant,
        theme.colorScheme.surfaceContainerLow,
        'No cap',
      ),
      BudgetAlertLevel.normal => (
        catAccent,
        catContainer,
        '${summary.utilizationBps ~/ 100}% used',
      ),
      BudgetAlertLevel.warning => (
        brand.warningAccent,
        brand.warningContainer,
        'Near cap (${summary.utilizationBps ~/ 100}%)',
      ),
      BudgetAlertLevel.reached => (
        brand.dangerAccent,
        brand.dangerContainer,
        'Cap reached',
      ),
      BudgetAlertLevel.exceeded => (
        brand.dangerAccent,
        brand.dangerContainer,
        'Over cap',
      ),
    };

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: catContainer,
                    child: Icon(iconData, color: catAccent, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          summary.category.label,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          summary.capCents > 0
                              ? 'Cap ${CurrencyFormatter.formatMinorUnits(summary.capCents)}'
                              : 'Tap Budgets to set a cap',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: badgeBg,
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
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    CurrencyFormatter.formatMinorUnits(summary.spentCents),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                  if (summary.capCents > 0)
                    Text(
                      summary.remainingCents >= 0
                          ? '${CurrencyFormatter.formatMinorUnits(summary.remainingCents)} left'
                          : '${CurrencyFormatter.formatMinorUnits(summary.remainingCents.abs())} over',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: summary.remainingCents < 0
                            ? brand.dangerAccent
                            : theme.colorScheme.onSurfaceVariant,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                ],
              ),
              if (summary.capCents > 0) ...<Widget>[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    color: badgeColor,
                    backgroundColor: theme.colorScheme.surfaceContainerLow,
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
