import 'package:exp_money/core/providers/core_providers.dart';
import 'package:exp_money/core/settings/user_profile_type.dart';
import 'package:exp_money/core/theme/app_theme.dart';
import 'package:exp_money/core/utils/currency_formatter.dart';
import 'package:exp_money/core/utils/month_key_utils.dart';
import 'package:exp_money/core/widgets/brand_logo_badge.dart';
import 'package:exp_money/features/analytics/domain/entities/financial_analytics_summary.dart';
import 'package:exp_money/features/analytics/presentation/providers/analytics_providers.dart';
import 'package:exp_money/features/analytics/presentation/widgets/finance_charts.dart';
import 'package:exp_money/features/analytics/presentation/widgets/opening_balance_dialog.dart';
import 'package:exp_money/features/auth/presentation/providers/auth_providers.dart';
import 'package:exp_money/features/budgets/domain/entities/monthly_budget_summary.dart';
import 'package:exp_money/features/budgets/presentation/providers/budget_providers.dart';
import 'package:exp_money/features/budgets/presentation/widgets/budget_cards.dart';
import 'package:exp_money/features/expenses/domain/entities/expense.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';
import 'package:exp_money/features/expenses/presentation/providers/expense_providers.dart';
import 'package:exp_money/features/expenses/presentation/screens/add_edit_expense_screen.dart';
import 'package:exp_money/features/expenses/presentation/widgets/expense_tile.dart';
import 'package:exp_money/features/income/domain/entities/income.dart';
import 'package:exp_money/features/income/presentation/providers/income_providers.dart';
import 'package:exp_money/features/income/presentation/screens/add_edit_income_screen.dart';
import 'package:exp_money/features/income/presentation/widgets/income_sources_sheet.dart';
import 'package:exp_money/features/income/presentation/widgets/income_tile.dart';
import 'package:exp_money/features/sync/presentation/providers/sync_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  var _showAllCategories = false;

  Future<void> _openExpenseEditor(String monthKey, [Expense? existing]) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddEditExpenseScreen(
          initialMonthKey: monthKey,
          existingExpense: existing,
        ),
      ),
    );
  }

  Future<void> _openIncomeEditor(String monthKey, [Income? existing]) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddEditIncomeScreen(
          initialMonthKey: monthKey,
          existingIncome: existing,
        ),
      ),
    );
  }

  Future<void> _confirmDeleteExpense(Expense expense) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete expense?'),
        content: Text(
          'Remove "${expense.title}" (${CurrencyFormatter.formatMinorUnits(expense.amountCents)})?',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(expenseActionsProvider.notifier).deleteExpense(expense);
    }
  }

  Future<void> _confirmDeleteIncome(Income income) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete income record?'),
        content: Text(
          'Remove "${income.title}" (${CurrencyFormatter.formatMinorUnits(income.amountCents)})?',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(incomeActionsProvider.notifier).deleteIncome(income);
    }
  }

  void _shiftPeriod(
    String monthKey,
    FinancialPeriodMode periodMode,
    int direction,
  ) {
    final delta = periodMode == FinancialPeriodMode.yearly
        ? direction * 12
        : direction;
    ref
        .read(selectedMonthKeyProvider.notifier)
        .selectMonth(MonthKeyUtils.shiftMonth(monthKey, delta));
  }

  @override
  Widget build(BuildContext context) {
    final monthKey = ref.watch(selectedMonthKeyProvider);
    final year = monthKey.substring(0, 4);
    final periodMode = ref.watch(dashboardPeriodModeProvider);
    final summaryAsync = ref.watch(monthlyBudgetSummaryProvider(monthKey));
    final overviewAsync = ref.watch(
      financialOverviewSummaryProvider(monthKey, periodMode),
    );
    final expensesAsync = periodMode == FinancialPeriodMode.monthly
        ? ref.watch(monthlyExpensesProvider(monthKey))
        : ref.watch(yearlyExpensesProvider(year));
    final incomesAsync = periodMode == FinancialPeriodMode.monthly
        ? ref.watch(monthlyIncomesProvider(monthKey))
        : ref.watch(yearlyIncomesProvider(year));
    final authUser = ref.watch(authStateProvider).value;
    final userType =
        ref.watch(activeUserProfileTypeProvider).value ??
        UserProfileType.workingProfessional;
    final syncState = ref.watch(syncControllerProvider);
    final theme = Theme.of(context);
    final brand = context.brandColors;

    final periodLabel = periodMode == FinancialPeriodMode.monthly
        ? MonthKeyUtils.formatReadableMonth(monthKey)
        : year;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openExpenseEditor(monthKey),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Log Expense'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
          children: <Widget>[
            Row(
              children: <Widget>[
                const BrandLogoBadge(size: 40, borderRadius: 13),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'EXP Money',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${userType.shortLabel} • ${authUser?.email ?? 'Local SQLite Mode'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (authUser != null)
                  IconButton(
                    tooltip: 'Sync with Firebase Cloud',
                    onPressed: syncState.isLoading
                        ? null
                        : () => ref
                              .read(syncControllerProvider.notifier)
                              .syncNow(),
                    icon: syncState.isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.sync_rounded),
                  ),
                _ThemeToggleButton(
                  isDark: theme.brightness == Brightness.dark,
                  onPressed: () => ref
                      .read(appThemeModeProvider.notifier)
                      .toggleLightDark(theme.brightness),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SegmentedButton<FinancialPeriodMode>(
              segments: <ButtonSegment<FinancialPeriodMode>>[
                for (final mode in FinancialPeriodMode.values)
                  ButtonSegment<FinancialPeriodMode>(
                    value: mode,
                    label: Text(mode.label),
                    icon: Icon(
                      mode == FinancialPeriodMode.monthly
                          ? Icons.calendar_view_month_rounded
                          : Icons.calendar_today_rounded,
                      size: 16,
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
            const SizedBox(height: 10),
            _MonthSelectorPill(
              label: periodLabel,
              onPrevious: () => _shiftPeriod(monthKey, periodMode, -1),
              onNext: () => _shiftPeriod(monthKey, periodMode, 1),
            ),
            const SizedBox(height: 14),
            overviewAsync.when(
              data: (overview) => _FinancialOverviewHeroCard(
                overview: overview,
                userType: userType,
                budgetSummary: summaryAsync.value,
                onEditOpeningBalance: () => showOpeningBalanceDialog(
                  context,
                  currentOpeningBalanceCents: overview.openingBalanceCents,
                ),
              ),
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Could not compute account overview: $error'),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () => _openIncomeEditor(monthKey),
                    icon: Icon(
                      Icons.add_card_rounded,
                      size: 18,
                      color: brand.incomeAccent,
                    ),
                    label: Text(userType.incomeActionLabel),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () => showIncomeSourcesSheet(context),
                  icon: const Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 18,
                  ),
                  label: const Text('Sources'),
                ),
              ],
            ),
            if (summaryAsync.value != null &&
                summaryAsync.value!.hasAnyAlert) ...<Widget>[
              const SizedBox(height: 12),
              BudgetAlertBanner(summary: summaryAsync.value!),
            ],
            if (overviewAsync.value != null) ...<Widget>[
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Income vs. Expenses (${overviewAsync.value!.year})',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      IncomeVsExpenseBarChart(
                        series: overviewAsync.value!.cashflowSeries,
                        highlightedMonthKey: monthKey,
                        height: 144,
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            summaryAsync.when(
              data: (summary) {
                final isStudent = userType == UserProfileType.student;
                final visibleCategories = _showAllCategories
                    ? ExpenseCategory.values
                    : ExpenseCategory.values
                          .where((cat) {
                            final item = summary.categorySummaries[cat]!;
                            final isPriority = isStudent
                                ? (cat == ExpenseCategory.food ||
                                      cat == ExpenseCategory.education ||
                                      cat == ExpenseCategory.travel)
                                : (cat == ExpenseCategory.fixed ||
                                      cat == ExpenseCategory.fun ||
                                      cat == ExpenseCategory.unexpected);
                            return item.spentCents > 0 ||
                                item.capCents > 0 ||
                                isPriority;
                          })
                          .toList(growable: false);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          'Monthly Budgets (${MonthKeyUtils.formatReadableMonth(monthKey)})',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        TextButton(
                          onPressed: () => setState(
                            () => _showAllCategories = !_showAllCategories,
                          ),
                          child: Text(
                            _showAllCategories ? 'Show key' : 'Show all 9',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    for (final category in visibleCategories) ...<Widget>[
                      CategoryBudgetCard(
                        summary: summary.categorySummaries[category]!,
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 8),
            Text(
              'Recent Transactions',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            _RecentTransactionsSection(
              expensesAsync: expensesAsync,
              incomesAsync: incomesAsync,
              onEditExpense: (expense) =>
                  _openExpenseEditor(expense.monthKey, expense),
              onDeleteExpense: _confirmDeleteExpense,
              onEditIncome: (income) =>
                  _openIncomeEditor(income.monthKey, income),
              onDeleteIncome: _confirmDeleteIncome,
            ),
          ],
        ),
      ),
    );
  }
}

class _FinancialOverviewHeroCard extends StatelessWidget {
  const _FinancialOverviewHeroCard({
    required this.overview,
    required this.userType,
    required this.onEditOpeningBalance,
    this.budgetSummary,
  });

  final FinancialOverviewSummary overview;
  final UserProfileType userType;
  final VoidCallback onEditOpeningBalance;
  final MonthlyBudgetSummary? budgetSummary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = context.brandColors;
    final savingsPositive = overview.periodSavingsCents >= 0;
    final budgetCapCents = budgetSummary?.totalBudgetCapCents ?? 0;
    final remainingBudgetCents = budgetSummary?.remainingBalanceCents ?? 0;
    final spendProgress = budgetCapCents > 0 && budgetSummary != null
        ? (budgetSummary!.totalExpenditureCents / budgetCapCents).clamp(
            0.0,
            1.0,
          )
        : 0.0;
    final needsStartingBalanceHint =
        overview.openingBalanceCents == 0 &&
        overview.allTimeIncomeCents == 0 &&
        overview.allTimeExpenseCents > 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: brand.heroBackground,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Total Account Balance',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: brand.heroForeground.withValues(alpha: 0.85),
                  fontWeight: FontWeight.w700,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: brand.heroChipBackground,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  overview.periodMode == FinancialPeriodMode.monthly
                      ? overview.monthKey
                      : overview.year,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: brand.heroForeground,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              CurrencyFormatter.formatMinorUnits(overview.accountBalanceCents),
              style: theme.textTheme.displaySmall?.copyWith(
                color: brand.heroForeground,
                fontWeight: FontWeight.w800,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 8),
          InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: onEditOpeningBalance,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: brand.heroChipBackground,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    overview.openingBalanceCents > 0
                        ? Icons.account_balance_wallet_outlined
                        : Icons.add_circle_outline_rounded,
                    size: 15,
                    color: brand.heroForeground,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      overview.openingBalanceCents > 0
                          ? 'Opening: ${CurrencyFormatter.formatMinorUnits(overview.openingBalanceCents)}'
                          : 'Set Opening Balance',
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: brand.heroForeground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (overview.openingBalanceCents > 0) ...<Widget>[
                    const SizedBox(width: 4),
                    Icon(
                      Icons.edit_rounded,
                      size: 13,
                      color: brand.heroForeground.withValues(alpha: 0.8),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (needsStartingBalanceHint) ...<Widget>[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: brand.heroChipBackground.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: brand.heroForeground,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      userType.emptyBalanceHint,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: brand.heroForeground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: _HeroStatPill(
                  label: '${overview.periodMode.label} Income',
                  value: CurrencyFormatter.formatMinorUnits(
                    overview.periodIncomeCents,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HeroStatPill(
                  label: '${overview.periodMode.label} Expenses',
                  value: CurrencyFormatter.formatMinorUnits(
                    overview.periodExpenseCents,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: _HeroStatPill(
                  label: '${overview.periodMode.label} Savings',
                  value: CurrencyFormatter.formatMinorUnits(
                    overview.periodSavingsCents,
                  ),
                  isNegative: !savingsPositive,
                ),
              ),
              if (budgetCapCents > 0) ...<Widget>[
                const SizedBox(width: 8),
                Expanded(
                  child: _HeroStatPill(
                    label: 'Budget Remaining',
                    value: CurrencyFormatter.formatMinorUnits(
                      remainingBudgetCents,
                    ),
                    isNegative: remainingBudgetCents < 0,
                  ),
                ),
              ],
            ],
          ),
          if (budgetCapCents > 0) ...<Widget>[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: spendProgress,
                minHeight: 7,
                color: brand.heroForeground,
                backgroundColor: brand.heroChipBackground.withValues(
                  alpha: 0.55,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeroStatPill extends StatelessWidget {
  const _HeroStatPill({
    required this.label,
    required this.value,
    this.isNegative = false,
  });

  final String label;
  final String value;
  final bool isNegative;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = context.brandColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: brand.heroChipBackground,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: brand.heroForeground.withValues(alpha: 0.72),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: theme.textTheme.titleSmall?.copyWith(
                color: isNegative ? brand.dangerAccent : brand.heroForeground,
                fontWeight: FontWeight.w800,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentTransactionsSection extends StatelessWidget {
  const _RecentTransactionsSection({
    required this.expensesAsync,
    required this.incomesAsync,
    required this.onEditExpense,
    required this.onDeleteExpense,
    required this.onEditIncome,
    required this.onDeleteIncome,
  });

  final AsyncValue<List<Expense>> expensesAsync;
  final AsyncValue<List<Income>> incomesAsync;
  final ValueChanged<Expense> onEditExpense;
  final ValueChanged<Expense> onDeleteExpense;
  final ValueChanged<Income> onEditIncome;
  final ValueChanged<Income> onDeleteIncome;

  @override
  Widget build(BuildContext context) {
    if (expensesAsync.isLoading || incomesAsync.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (expensesAsync.hasError || incomesAsync.hasError) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Unable to load recent transactions: '
            '${expensesAsync.error ?? incomesAsync.error}',
          ),
        ),
      );
    }

    final expenses = expensesAsync.value ?? const <Expense>[];
    final incomes = incomesAsync.value ?? const <Income>[];
    final items =
        <_RecentTx>[
          for (final e in expenses)
            _RecentTx(
              date: e.expenseDate,
              createdAtMs: e.createdAtMs,
              expense: e,
            ),
          for (final i in incomes)
            _RecentTx(
              date: i.incomeDate,
              createdAtMs: i.createdAtMs,
              income: i,
            ),
        ]..sort((a, b) {
          final dateCmp = b.date.compareTo(a.date);
          if (dateCmp != 0) {
            return dateCmp;
          }
          return b.createdAtMs.compareTo(a.createdAtMs);
        });

    final topItems = items.take(8).toList(growable: false);
    if (topItems.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: <Widget>[
              Icon(
                Icons.receipt_long_outlined,
                size: 36,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 8),
              Text(
                'No income or expenses recorded yet for this period.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: <Widget>[
        for (final item in topItems) ...<Widget>[
          if (item.expense != null)
            ExpenseTile(
              expense: item.expense!,
              onTap: () => onEditExpense(item.expense!),
              onDelete: () => onDeleteExpense(item.expense!),
            )
          else if (item.income != null)
            IncomeTile(
              income: item.income!,
              onTap: () => onEditIncome(item.income!),
              onDelete: () => onDeleteIncome(item.income!),
            ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _RecentTx {
  const _RecentTx({
    required this.date,
    required this.createdAtMs,
    this.expense,
    this.income,
  });

  final String date;
  final int createdAtMs;
  final Expense? expense;
  final Income? income;
}

class _ThemeToggleButton extends StatelessWidget {
  const _ThemeToggleButton({
    required this.isDark,
    required this.onPressed,
  });

  final bool isDark;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerLowest,
      shape: StadiumBorder(
        side: BorderSide(color: context.brandColors.cardBorder),
      ),
      child: InkWell(
        onTap: onPressed,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 6),
              Text(
                isDark ? 'Light' : 'Dark',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthSelectorPill extends StatelessWidget {
  const _MonthSelectorPill({
    required this.label,
    required this.onPrevious,
    required this.onNext,
  });

  final String label;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: context.brandColors.cardBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          IconButton(
            tooltip: 'Previous period',
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.chevron_left_rounded, size: 22),
            onPressed: onPrevious,
          ),
          Text(
            label,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          IconButton(
            tooltip: 'Next period',
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.chevron_right_rounded, size: 22),
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}
