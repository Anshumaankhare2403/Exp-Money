import 'package:exp_money/core/providers/core_providers.dart';
import 'package:exp_money/core/settings/user_profile_type.dart';
import 'package:exp_money/core/theme/app_theme.dart';
import 'package:exp_money/core/utils/currency_formatter.dart';
import 'package:exp_money/core/utils/month_key_utils.dart';
import 'package:exp_money/core/widgets/category_visuals.dart';
import 'package:exp_money/features/analytics/domain/entities/financial_analytics_summary.dart';
import 'package:exp_money/features/analytics/presentation/providers/analytics_providers.dart';
import 'package:exp_money/features/analytics/presentation/widgets/finance_charts.dart';
import 'package:exp_money/features/analytics/presentation/widgets/opening_balance_dialog.dart';
import 'package:exp_money/features/auth/presentation/providers/auth_providers.dart';
import 'package:exp_money/features/backup/domain/entities/backup_operation_result.dart';
import 'package:exp_money/features/backup/presentation/providers/backup_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Analytics and financial reports hub with Monthly/Yearly insights and exports.
class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  Future<void> _handleExport(
    BuildContext context,
    WidgetRef ref,
    Future<BackupOperationResult?> Function() action,
  ) async {
    final result = await action();
    if (!context.mounted) {
      return;
    }
    final controllerState = ref.read(backupControllerProvider);
    if (controllerState.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: ${controllerState.error}')),
      );
      return;
    }
    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Exported ${result.recordsProcessed} records'
            '${result.savedFileName != null ? ' to ${result.savedFileName}' : ''}.',
          ),
        ),
      );
    }
  }

  void _shiftPeriod(
    WidgetRef ref,
    String monthKey,
    FinancialPeriodMode mode,
    int direction,
  ) {
    final delta = mode == FinancialPeriodMode.yearly
        ? direction * 12
        : direction;
    ref
        .read(selectedMonthKeyProvider.notifier)
        .selectMonth(MonthKeyUtils.shiftMonth(monthKey, delta));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final brand = theme.extension<AppBrandColors>() ?? AppBrandColors.light;
    final monthKey = ref.watch(selectedMonthKeyProvider);
    final periodMode = ref.watch(dashboardPeriodModeProvider);
    final overviewAsync = ref.watch(
      financialOverviewSummaryProvider(monthKey, periodMode),
    );
    final userType =
        ref.watch(activeUserProfileTypeProvider).value ??
        UserProfileType.workingProfessional;
    final backupAsync = ref.watch(backupControllerProvider);
    final isExporting = backupAsync.isLoading;

    final periodLabel = periodMode == FinancialPeriodMode.monthly
        ? MonthKeyUtils.formatReadableMonth(monthKey)
        : monthKey.substring(0, 4);

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics & Reports')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
        children: <Widget>[
          SegmentedButton<FinancialPeriodMode>(
            segments: <ButtonSegment<FinancialPeriodMode>>[
              for (final mode in FinancialPeriodMode.values)
                ButtonSegment<FinancialPeriodMode>(
                  value: mode,
                  label: Text('${mode.label} Summary'),
                  icon: Icon(
                    mode == FinancialPeriodMode.monthly
                        ? Icons.calendar_view_month_rounded
                        : Icons.calendar_today_rounded,
                    size: 18,
                  ),
                ),
            ],
            selected: <FinancialPeriodMode>{periodMode},
            onSelectionChanged: (selection) {
              if (selection.isNotEmpty) {
                ref
                    .read(dashboardPeriodModeProvider.notifier)
                    .setMode(selection.first);
              }
            },
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                children: <Widget>[
                  IconButton(
                    tooltip: 'Previous period',
                    onPressed: () =>
                        _shiftPeriod(ref, monthKey, periodMode, -1),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Expanded(
                    child: Text(
                      periodLabel,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Next period',
                    onPressed: () => _shiftPeriod(ref, monthKey, periodMode, 1),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          overviewAsync.when(
            data: (summary) => _AnalyticsBody(
              summary: summary,
              userType: userType,
              brand: brand,
              isExporting: isExporting,
              onEditOpeningBalance: () => showOpeningBalanceDialog(
                context,
                currentOpeningBalanceCents: summary.openingBalanceCents,
              ),
              onExportExcel: () => _handleExport(
                context,
                ref,
                ref.read(backupControllerProvider.notifier).exportExcel,
              ),
              onExportCsv: () => _handleExport(
                context,
                ref,
                ref.read(backupControllerProvider.notifier).exportCsv,
              ),
            ),
            loading: () => const Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) => Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text('Could not compute analytics: $error'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnalyticsBody extends StatelessWidget {
  const _AnalyticsBody({
    required this.summary,
    required this.userType,
    required this.brand,
    required this.isExporting,
    required this.onEditOpeningBalance,
    required this.onExportExcel,
    required this.onExportCsv,
  });

  final FinancialOverviewSummary summary;
  final UserProfileType userType;
  final AppBrandColors brand;
  final bool isExporting;
  final VoidCallback onEditOpeningBalance;
  final VoidCallback onExportExcel;
  final VoidCallback onExportCsv;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final savingsPositive = summary.periodSavingsCents >= 0;
    final savingsColor = savingsPositive
        ? brand.incomeAccent
        : brand.dangerAccent;
    final savingsRatePct = (summary.savingsRateBps / 100).toStringAsFixed(1);

    final activeExpenseShares = summary.expenseShares
        .where((s) => s.spentCents > 0)
        .toList(growable: false);
    final isStudent = userType == UserProfileType.student;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 16,
                  backgroundColor: isStudent
                      ? brand.incomeContainer
                      : brand.fixedContainer,
                  child: Icon(
                    isStudent ? Icons.school_rounded : Icons.work_rounded,
                    size: 17,
                    color: isStudent
                        ? brand.incomeAccent
                        : theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${userType.label} View',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        userType.analyticsFocusNote,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: _KpiTile(
                label: 'Account Balance',
                value: CurrencyFormatter.formatMinorUnits(
                  summary.accountBalanceCents,
                ),
                subtitle: summary.openingBalanceCents > 0
                    ? 'Opening ${CurrencyFormatter.formatMinorUnits(summary.openingBalanceCents)} + net'
                    : 'Tap to set opening balance',
                accent: theme.colorScheme.primary,
                onTap: onEditOpeningBalance,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _KpiTile(
                label: '${summary.periodMode.label} Savings',
                value: CurrencyFormatter.formatMinorUnits(
                  summary.periodSavingsCents,
                ),
                subtitle: summary.periodIncomeCents > 0
                    ? '$savingsRatePct% savings rate'
                    : 'Log income to calculate rate',
                accent: savingsColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: _KpiTile(
                label: '${summary.periodMode.label} Income',
                value: CurrencyFormatter.formatMinorUnits(
                  summary.periodIncomeCents,
                ),
                subtitle: summary.year,
                accent: brand.incomeAccent,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _KpiTile(
                label: '${summary.periodMode.label} Expenses',
                value: CurrencyFormatter.formatMinorUnits(
                  summary.periodExpenseCents,
                ),
                subtitle: summary.year,
                accent: brand.funAccent,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Income vs. Expenses (${summary.year})',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Tap any month bar to inspect net monthly figures.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                IncomeVsExpenseBarChart(
                  series: summary.cashflowSeries,
                  highlightedMonthKey: summary.monthKey,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Spending by Category (${summary.periodMode.label})',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                Center(
                  child: CategoryDonutChart(
                    shares: summary.expenseShares,
                    totalExpenseCents: summary.periodExpenseCents,
                  ),
                ),
                const SizedBox(height: 16),
                if (activeExpenseShares.isEmpty)
                  Text(
                    'No expenses recorded for this period.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  )
                else
                  for (final share in activeExpenseShares) ...<Widget>[
                    _CategoryShareRow(share: share, brand: brand),
                    const SizedBox(height: 10),
                  ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Income Breakdown (${summary.periodMode.label})',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                if (summary.incomeShares.isEmpty)
                  Text(
                    'No income entries recorded for this period.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  )
                else
                  for (final share in summary.incomeShares) ...<Widget>[
                    _IncomeShareRow(share: share, brand: brand),
                    const SizedBox(height: 10),
                  ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Planned vs. Actual Budgets (${MonthKeyUtils.formatReadableMonth(summary.monthKey)})',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                PlannedVsActualComparisonList(entries: summary.plannedVsActual),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Download Financial Reports',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Export complete Income, Expense, Budget & Cashflow tables via Android Storage Access Framework.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: isExporting ? null : onExportExcel,
                  icon: const Icon(Icons.table_chart_outlined),
                  label: const Text('Export Excel Report (.xlsx)'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: isExporting ? null : onExportCsv,
                  icon: const Icon(Icons.description_outlined),
                  label: const Text('Export Expenses CSV (.csv)'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.accent,
    this.onTap,
  });

  final String label;
  final String value;
  final String subtitle;
  final Color accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryShareRow extends StatelessWidget {
  const _CategoryShareRow({required this.share, required this.brand});

  final ExpenseCategoryShare share;
  final AppBrandColors brand;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (accent, container) = brand.colorsForCategory(share.category);
    final pct = (share.shareBps / 100).toStringAsFixed(1);

    return Row(
      children: <Widget>[
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: container,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            CategoryVisuals.iconForExpenseCategory(share.category),
            size: 18,
            color: accent,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Text(
                    share.category.label,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$pct%',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    CurrencyFormatter.formatMinorUnits(share.spentCents),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  minHeight: 6,
                  value: (share.shareBps / 10000).clamp(0.0, 1.0),
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  color: accent,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _IncomeShareRow extends StatelessWidget {
  const _IncomeShareRow({required this.share, required this.brand});

  final IncomeCategoryShare share;
  final AppBrandColors brand;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = (share.shareBps / 100).toStringAsFixed(1);

    return Row(
      children: <Widget>[
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: brand.incomeContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            CategoryVisuals.iconForIncomeCategory(share.category),
            size: 18,
            color: brand.incomeAccent,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Text(
                    share.category.label,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$pct%',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    CurrencyFormatter.formatMinorUnits(share.amountCents),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: brand.incomeAccent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  minHeight: 6,
                  value: (share.shareBps / 10000).clamp(0.0, 1.0),
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  color: brand.incomeAccent,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
