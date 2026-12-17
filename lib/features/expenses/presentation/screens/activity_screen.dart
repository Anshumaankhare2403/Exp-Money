import 'package:exp_money/core/providers/core_providers.dart';
import 'package:exp_money/core/theme/app_theme.dart';
import 'package:exp_money/core/utils/currency_formatter.dart';
import 'package:exp_money/core/utils/month_key_utils.dart';
import 'package:exp_money/core/widgets/category_visuals.dart';
import 'package:exp_money/features/expenses/domain/entities/expense.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';
import 'package:exp_money/features/expenses/presentation/providers/expense_providers.dart';
import 'package:exp_money/features/expenses/presentation/screens/add_edit_expense_screen.dart';
import 'package:exp_money/features/expenses/presentation/widgets/expense_tile.dart';
import 'package:exp_money/features/income/domain/entities/income.dart';
import 'package:exp_money/features/income/domain/entities/income_category.dart';
import 'package:exp_money/features/income/presentation/providers/income_providers.dart';
import 'package:exp_money/features/income/presentation/screens/add_edit_income_screen.dart';
import 'package:exp_money/features/income/presentation/widgets/income_sources_sheet.dart';
import 'package:exp_money/features/income/presentation/widgets/income_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum _ActivityTypeFilter { all, expenses, income }

enum _ActivityScopeFilter { month, year, allTime }

/// Searchable and filterable activity ledger combining Expenses and Income.
class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  var _typeFilter = _ActivityTypeFilter.all;
  var _scopeFilter = _ActivityScopeFilter.month;
  ExpenseCategory? _selectedExpenseCategory;
  IncomeCategory? _selectedIncomeCategory;
  var _receiptsOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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

  Future<void> _deleteExpense(Expense expense) async {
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

  Future<void> _deleteIncome(Income income) async {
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = context.brandColors;
    final monthKey = ref.watch(selectedMonthKeyProvider);
    final year = monthKey.substring(0, 4);

    final expensesAsync = switch (_scopeFilter) {
      _ActivityScopeFilter.month => ref.watch(
        monthlyExpensesProvider(monthKey),
      ),
      _ActivityScopeFilter.year => ref.watch(yearlyExpensesProvider(year)),
      _ActivityScopeFilter.allTime => ref.watch(allExpensesProvider),
    };
    final incomesAsync = switch (_scopeFilter) {
      _ActivityScopeFilter.month => ref.watch(monthlyIncomesProvider(monthKey)),
      _ActivityScopeFilter.year => ref.watch(yearlyIncomesProvider(year)),
      _ActivityScopeFilter.allTime => ref.watch(allIncomesProvider),
    };

    final query = _searchQuery.trim().toLowerCase();
    final expenses = expensesAsync.value ?? const <Expense>[];
    final incomes = incomesAsync.value ?? const <Income>[];
    final isLoading = expensesAsync.isLoading || incomesAsync.isLoading;

    final entries = <_LedgerItem>[];
    if (_typeFilter != _ActivityTypeFilter.income) {
      for (final expense in expenses) {
        if (_selectedExpenseCategory != null &&
            expense.category != _selectedExpenseCategory) {
          continue;
        }
        if (_receiptsOnly &&
            (expense.receiptPath == null || expense.receiptPath!.isEmpty)) {
          continue;
        }
        if (query.isNotEmpty) {
          final haystack =
              '${expense.title} ${expense.note ?? ''} ${expense.category.label} ${expense.expenseDate}'
                  .toLowerCase();
          if (!haystack.contains(query)) {
            continue;
          }
        }
        entries.add(_LedgerItem.expense(expense));
      }
    }

    if (_typeFilter != _ActivityTypeFilter.expenses && !_receiptsOnly) {
      for (final income in incomes) {
        if (_selectedIncomeCategory != null &&
            income.category != _selectedIncomeCategory) {
          continue;
        }
        if (query.isNotEmpty) {
          final haystack =
              '${income.title} ${income.sourceName} ${income.note ?? ''} ${income.category.label} ${income.incomeDate}'
                  .toLowerCase();
          if (!haystack.contains(query)) {
            continue;
          }
        }
        entries.add(_LedgerItem.income(income));
      }
    }

    entries.sort((a, b) {
      final dateCmp = b.date.compareTo(a.date);
      if (dateCmp != 0) {
        return dateCmp;
      }
      return b.createdAtMs.compareTo(a.createdAtMs);
    });

    var filteredIncomeCents = 0;
    var filteredExpenseCents = 0;
    for (final entry in entries) {
      if (entry.income != null) {
        filteredIncomeCents += entry.income!.amountCents;
      } else if (entry.expense != null) {
        filteredExpenseCents += entry.expense!.amountCents;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity & Search'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Manage Income Sources',
            onPressed: () => showIncomeSourcesSheet(context),
            icon: const Icon(Icons.account_balance_wallet_outlined),
          ),
          IconButton(
            tooltip: 'Add Income',
            onPressed: () => _openIncomeEditor(monthKey),
            icon: Icon(Icons.add_card_rounded, color: brand.incomeAccent),
          ),
          IconButton(
            tooltip: 'Log Expense',
            onPressed: () => _openExpenseEditor(monthKey),
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
        children: <Widget>[
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _searchQuery = value),
            decoration: InputDecoration(
              hintText: 'Search title, note, source, or category...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                      icon: const Icon(Icons.close_rounded),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          SegmentedButton<_ActivityTypeFilter>(
            segments: const <ButtonSegment<_ActivityTypeFilter>>[
              ButtonSegment<_ActivityTypeFilter>(
                value: _ActivityTypeFilter.all,
                label: Text('All'),
              ),
              ButtonSegment<_ActivityTypeFilter>(
                value: _ActivityTypeFilter.expenses,
                label: Text('Expenses'),
              ),
              ButtonSegment<_ActivityTypeFilter>(
                value: _ActivityTypeFilter.income,
                label: Text('Income'),
              ),
            ],
            selected: <_ActivityTypeFilter>{_typeFilter},
            onSelectionChanged: (selection) {
              if (selection.isEmpty) {
                return;
              }
              setState(() {
                _typeFilter = selection.first;
                _selectedExpenseCategory = null;
                _selectedIncomeCategory = null;
                if (_typeFilter == _ActivityTypeFilter.income) {
                  _receiptsOnly = false;
                }
              });
            },
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                ChoiceChip(
                  label: Text(MonthKeyUtils.formatReadableMonth(monthKey)),
                  selected: _scopeFilter == _ActivityScopeFilter.month,
                  onSelected: (_) =>
                      setState(() => _scopeFilter = _ActivityScopeFilter.month),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text('Year $year'),
                  selected: _scopeFilter == _ActivityScopeFilter.year,
                  onSelected: (_) =>
                      setState(() => _scopeFilter = _ActivityScopeFilter.year),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('All Time'),
                  selected: _scopeFilter == _ActivityScopeFilter.allTime,
                  onSelected: (_) => setState(
                    () => _scopeFilter = _ActivityScopeFilter.allTime,
                  ),
                ),
                if (_typeFilter != _ActivityTypeFilter.income) ...<Widget>[
                  const SizedBox(width: 8),
                  FilterChip(
                    avatar: const Icon(Icons.receipt_long_rounded, size: 16),
                    label: const Text('With Receipt'),
                    selected: _receiptsOnly,
                    onSelected: (selected) =>
                        setState(() => _receiptsOnly = selected),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (_typeFilter != _ActivityTypeFilter.income)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <Widget>[
                  FilterChip(
                    label: const Text('All Categories'),
                    selected: _selectedExpenseCategory == null,
                    onSelected: (_) =>
                        setState(() => _selectedExpenseCategory = null),
                  ),
                  for (final category in ExpenseCategory.values) ...<Widget>[
                    const SizedBox(width: 8),
                    FilterChip(
                      avatar: Icon(
                        CategoryVisuals.iconForExpenseCategory(category),
                        size: 16,
                      ),
                      label: Text(category.label),
                      selected: _selectedExpenseCategory == category,
                      onSelected: (selected) => setState(
                        () => _selectedExpenseCategory = selected
                            ? category
                            : null,
                      ),
                    ),
                  ],
                ],
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <Widget>[
                  FilterChip(
                    label: const Text('All Income'),
                    selected: _selectedIncomeCategory == null,
                    onSelected: (_) =>
                        setState(() => _selectedIncomeCategory = null),
                  ),
                  for (final category in IncomeCategory.values) ...<Widget>[
                    const SizedBox(width: 8),
                    FilterChip(
                      avatar: Icon(
                        CategoryVisuals.iconForIncomeCategory(category),
                        size: 16,
                      ),
                      label: Text(category.label),
                      selected: _selectedIncomeCategory == category,
                      onSelected: (selected) => setState(
                        () => _selectedIncomeCategory = selected
                            ? category
                            : null,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: <Widget>[
                  Text(
                    '${entries.length} matching',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  if (_typeFilter != _ActivityTypeFilter.expenses)
                    Text(
                      '+${CurrencyFormatter.formatMinorUnits(filteredIncomeCents)}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: brand.incomeAccent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  if (_typeFilter == _ActivityTypeFilter.all)
                    const SizedBox(width: 10),
                  if (_typeFilter != _ActivityTypeFilter.income)
                    Text(
                      '-${CurrencyFormatter.formatMinorUnits(filteredExpenseCents)}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (isLoading && entries.isEmpty)
            const Padding(
              padding: EdgeInsets.all(36),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (entries.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  children: <Widget>[
                    Icon(
                      Icons.manage_search_rounded,
                      size: 40,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No matching transactions',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Try clearing filters or log a new income or expense.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            for (final entry in entries) ...<Widget>[
              if (entry.expense != null)
                ExpenseTile(
                  expense: entry.expense!,
                  onTap: () => _openExpenseEditor(
                    entry.expense!.monthKey,
                    entry.expense,
                  ),
                  onDelete: () => _deleteExpense(entry.expense!),
                )
              else if (entry.income != null)
                IncomeTile(
                  income: entry.income!,
                  onTap: () =>
                      _openIncomeEditor(entry.income!.monthKey, entry.income),
                  onDelete: () => _deleteIncome(entry.income!),
                ),
              const SizedBox(height: 8),
            ],
        ],
      ),
    );
  }
}

class _LedgerItem {
  const _LedgerItem._({
    required this.date,
    required this.createdAtMs,
    this.expense,
    this.income,
  });

  factory _LedgerItem.expense(Expense expense) => _LedgerItem._(
    date: expense.expenseDate,
    createdAtMs: expense.createdAtMs,
    expense: expense,
  );

  factory _LedgerItem.income(Income income) => _LedgerItem._(
    date: income.incomeDate,
    createdAtMs: income.createdAtMs,
    income: income,
  );

  final String date;
  final int createdAtMs;
  final Expense? expense;
  final Income? income;
}
