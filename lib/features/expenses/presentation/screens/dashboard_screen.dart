import 'package:exp_money/core/providers/core_providers.dart';
import 'package:exp_money/core/utils/currency_formatter.dart';
import 'package:exp_money/core/utils/month_key_utils.dart';
import 'package:exp_money/features/budgets/presentation/providers/budget_providers.dart';
import 'package:exp_money/features/budgets/presentation/widgets/budget_cards.dart';
import 'package:exp_money/features/expenses/domain/entities/expense.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';
import 'package:exp_money/features/expenses/presentation/providers/expense_providers.dart';
import 'package:exp_money/features/expenses/presentation/screens/add_edit_expense_screen.dart';
import 'package:exp_money/features/expenses/presentation/widgets/expense_tile.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: Text(MonthKeyUtils.formatReadableMonth(monthKey)),
        actions: <Widget>[
          IconButton(
            tooltip: 'Previous month',
            icon: const Icon(Icons.chevron_left),
            onPressed: () =>
                ref.read(selectedMonthKeyProvider.notifier).previousMonth(),
          ),
          IconButton(
            tooltip: 'Next month',
            icon: const Icon(Icons.chevron_right),
            onPressed: () =>
                ref.read(selectedMonthKeyProvider.notifier).nextMonth(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(monthKey),
        icon: const Icon(Icons.add),
        label: const Text('Log Expense'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: <Widget>[
          summaryAsync.when(
            data: (summary) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Card(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Monthly Expenditure',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          CurrencyFormatter.formatMinorUnits(
                            summary.totalExpenditureCents,
                          ),
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              'Total Caps: ${CurrencyFormatter.formatMinorUnits(summary.totalBudgetCapCents)}',
                            ),
                            Text(
                              'Remaining: ${CurrencyFormatter.formatMinorUnits(summary.remainingBalanceCents)}',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: summary.remainingBalanceCents < 0
                                    ? Theme.of(context).colorScheme.error
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (summary.hasAnyAlert) ...<Widget>[
                  const SizedBox(height: 12),
                  BudgetAlertBanner(summary: summary),
                ],
                const SizedBox(height: 12),
                for (final category in ExpenseCategory.values) ...<Widget>[
                  CategoryBudgetCard(
                    summary: summary.categorySummaries[category]!,
                  ),
                  const SizedBox(height: 8),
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
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: <Widget>[
              FilterChip(
                label: const Text('All'),
                selected: _selectedFilter == null,
                onSelected: (_) => setState(() => _selectedFilter = null),
              ),
              for (final category in ExpenseCategory.values)
                FilterChip(
                  label: Text(category.label),
                  selected: _selectedFilter == category,
                  onSelected: (_) => setState(() => _selectedFilter = category),
                ),
            ],
          ),
          const SizedBox(height: 8),
          expensesAsync.when(
            data: (expenses) {
              final filtered = _selectedFilter == null
                  ? expenses
                  : expenses
                        .where((item) => item.category == _selectedFilter)
                        .toList(growable: false);

              if (filtered.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Text('No expenses logged for this month yet.'),
                  ),
                );
              }

              return Column(
                children: <Widget>[
                  for (final expense in filtered)
                    ExpenseTile(
                      expense: expense,
                      onTap: () => _openEditor(monthKey, expense),
                      onDelete: () => ref
                          .read(expenseActionsProvider.notifier)
                          .deleteExpense(expense),
                    ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Text('Failed to load expenses: $error'),
          ),
        ],
      ),
    );
  }
}
