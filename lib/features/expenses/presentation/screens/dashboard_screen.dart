import 'package:exp_money/core/providers/core_providers.dart';
import 'package:exp_money/core/theme/app_theme.dart';
import 'package:exp_money/core/utils/currency_formatter.dart';
import 'package:exp_money/core/utils/month_key_utils.dart';
import 'package:exp_money/core/widgets/brand_logo_badge.dart';
import 'package:exp_money/features/auth/presentation/providers/auth_providers.dart';
import 'package:exp_money/features/budgets/domain/entities/monthly_budget_summary.dart';
import 'package:exp_money/features/budgets/presentation/providers/budget_providers.dart';
import 'package:exp_money/features/budgets/presentation/widgets/budget_cards.dart';
import 'package:exp_money/features/expenses/domain/entities/expense.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';
import 'package:exp_money/features/expenses/presentation/providers/expense_providers.dart';
import 'package:exp_money/features/expenses/presentation/screens/add_edit_expense_screen.dart';
import 'package:exp_money/features/expenses/presentation/widgets/expense_tile.dart';
import 'package:exp_money/features/sync/presentation/providers/sync_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  ExpenseCategory? _selectedFilter;

  Future<void> _openEditor(String monthKey, [Expense? existing]) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddEditExpenseScreen(
          initialMonthKey: monthKey,
          existingExpense: existing,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final monthKey = ref.watch(selectedMonthKeyProvider);
    final summaryAsync = ref.watch(monthlyBudgetSummaryProvider(monthKey));
    final expensesAsync = ref.watch(monthlyExpensesProvider(monthKey));
    final authUser = ref.watch(authStateProvider).value;
    final syncState = ref.watch(syncControllerProvider);
    final theme = Theme.of(context);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(monthKey),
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
                        authUser?.email ?? 'Local SQLite Mode',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (authUser != null) ...<Widget>[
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
                ],
                _ThemeToggleButton(
                  isDark: theme.brightness == Brightness.dark,
                  onPressed: () => ref
                      .read(appThemeModeProvider.notifier)
                      .toggleLightDark(theme.brightness),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _MonthSelectorPill(
              label: MonthKeyUtils.formatReadableMonth(monthKey),
              onPrevious: () =>
                  ref.read(selectedMonthKeyProvider.notifier).previousMonth(),
              onNext: () =>
                  ref.read(selectedMonthKeyProvider.notifier).nextMonth(),
            ),
            const SizedBox(height: 16),
            summaryAsync.when(
              data: (summary) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _MonthlyHeroCard(summary: summary),
                  if (summary.hasAnyAlert) ...<Widget>[
                    const SizedBox(height: 12),
                    BudgetAlertBanner(summary: summary),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    'Categories',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final category in ExpenseCategory.values) ...<Widget>[
                    CategoryBudgetCard(
                      summary: summary.categorySummaries[category]!,
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Could not load monthly summary: $error'),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  'Recent Expenses',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <Widget>[
                  FilterChip(
                    label: const Text('All'),
                    selected: _selectedFilter == null,
                    onSelected: (_) => setState(() => _selectedFilter = null),
                  ),
                  for (final category in ExpenseCategory.values) ...<Widget>[
                    const SizedBox(width: 8),
                    FilterChip(
                      label: Text(category.label),
                      selected: _selectedFilter == category,
                      onSelected: (_) =>
                          setState(() => _selectedFilter = category),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
            expensesAsync.when(
              data: (expenses) {
                final filtered = _selectedFilter == null
                    ? expenses
                    : expenses
                          .where((item) => item.category == _selectedFilter)
                          .toList(growable: false);

                if (filtered.isEmpty) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 28,
                      ),
                      child: Column(
                        children: <Widget>[
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 36,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No expenses logged for this month yet.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return Column(
                  children: <Widget>[
                    for (final expense in filtered) ...<Widget>[
                      ExpenseTile(
                        expense: expense,
                        onTap: () => _openEditor(monthKey, expense),
                        onDelete: () => ref
                            .read(expenseActionsProvider.notifier)
                            .deleteExpense(expense),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Text('Failed to load expenses: $error'),
            ),
          ],
        ),
      ),
    );
  }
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
            tooltip: 'Previous month',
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
            tooltip: 'Next month',
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.chevron_right_rounded, size: 22),
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}

class _MonthlyHeroCard extends StatelessWidget {
  const _MonthlyHeroCard({required this.summary});

  final MonthlyBudgetSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = context.brandColors;
    final progress = summary.totalBudgetCapCents > 0
        ? (summary.totalExpenditureCents / summary.totalBudgetCapCents).clamp(
            0.0,
            1.0,
          )
        : 0.0;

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
                'Monthly Expenditure',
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
                  summary.monthKey,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: brand.heroForeground,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            CurrencyFormatter.formatMinorUnits(summary.totalExpenditureCents),
            style: theme.textTheme.displaySmall?.copyWith(
              color: brand.heroForeground,
              fontWeight: FontWeight.w800,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
          if (summary.totalBudgetCapCents > 0) ...<Widget>[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                color: brand.heroForeground,
                backgroundColor: brand.heroChipBackground.withValues(
                  alpha: 0.55,
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: _HeroStatPill(
                  label: 'Total Caps',
                  value: CurrencyFormatter.formatMinorUnits(
                    summary.totalBudgetCapCents,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _HeroStatPill(
                  label: 'Remaining',
                  value: CurrencyFormatter.formatMinorUnits(
                    summary.remainingBalanceCents,
                  ),
                  isNegative: summary.remainingBalanceCents < 0,
                ),
              ),
            ],
          ),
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: brand.heroChipBackground,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: brand.heroForeground.withValues(alpha: 0.72),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              color: isNegative ? brand.dangerAccent : brand.heroForeground,
              fontWeight: FontWeight.w800,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
