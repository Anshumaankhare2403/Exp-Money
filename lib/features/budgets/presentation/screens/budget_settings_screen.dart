import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/providers/core_providers.dart';
import 'package:exp_money/core/theme/app_theme.dart';
import 'package:exp_money/core/utils/currency_formatter.dart';
import 'package:exp_money/core/utils/month_key_utils.dart';
import 'package:exp_money/core/widgets/category_visuals.dart';
import 'package:exp_money/features/analytics/domain/entities/financial_analytics_summary.dart';
import 'package:exp_money/features/analytics/presentation/widgets/finance_charts.dart';
import 'package:exp_money/features/budgets/domain/entities/budget_alert_level.dart';
import 'package:exp_money/features/budgets/domain/entities/monthly_budget_summary.dart';
import 'package:exp_money/features/budgets/presentation/providers/budget_providers.dart';
import 'package:exp_money/features/budgets/presentation/widgets/budget_cards.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BudgetSettingsScreen extends ConsumerStatefulWidget {
  const BudgetSettingsScreen({super.key});

  @override
  ConsumerState<BudgetSettingsScreen> createState() =>
      _BudgetSettingsScreenState();
}

class _BudgetSettingsScreenState extends ConsumerState<BudgetSettingsScreen> {
  Future<void> _editOverallCap({
    required String monthKey,
    required int currentCapCents,
    required int currentThresholdBps,
  }) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _EditBudgetThresholdDialog(
        title: 'Overall Monthly Budget',
        amountLabel: 'Overall Cap (${AppConfig.defaultCurrencySymbol})',
        hintText: '0.00 to disable overall cap',
        currentCapCents: currentCapCents,
        currentThresholdBps: currentThresholdBps,
        onSave: (capCents, thresholdBps) => ref
            .read(budgetCapActionsProvider.notifier)
            .saveOverallCap(
              monthKey: monthKey,
              capCents: capCents,
              warningThresholdBps: thresholdBps,
            ),
      ),
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(content: Text('Overall monthly budget updated.')),
        );
    }
  }

  Future<void> _editCap({
    required String monthKey,
    required ExpenseCategory category,
    required int currentCapCents,
    required int currentThresholdBps,
  }) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _EditBudgetThresholdDialog(
        title: '${category.label} Budget Cap',
        amountLabel: 'Monthly Cap (${AppConfig.defaultCurrencySymbol})',
        hintText: '0.00 to disable cap',
        currentCapCents: currentCapCents,
        currentThresholdBps: currentThresholdBps,
        onSave: (capCents, thresholdBps) => ref
            .read(budgetCapActionsProvider.notifier)
            .saveCap(
              monthKey: monthKey,
              category: category,
              capCents: capCents,
              warningThresholdBps: thresholdBps,
            ),
      ),
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(content: Text('${category.label} budget cap updated.')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final monthKey = ref.watch(selectedMonthKeyProvider);
    final capsAsync = ref.watch(monthlyBudgetCapsProvider(monthKey));
    final overallAsync = ref.watch(overallMonthlyCapProvider(monthKey));
    final summaryAsync = ref.watch(monthlyBudgetSummaryProvider(monthKey));
    final brand = context.brandColors;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: capsAsync.when(
          data: (caps) {
            final summary = summaryAsync.value;
            final overallCap = overallAsync.value;
            final totalCapCents = caps.values.fold<int>(
              0,
              (sum, item) => sum + item.capCents,
            );
            final effectiveBudgetCents =
                overallCap != null && overallCap.capCents > 0
                ? overallCap.capCents
                : totalCapCents;
            final spentCents = summary?.totalExpenditureCents ?? 0;
            final remainingCents = effectiveBudgetCents > 0
                ? effectiveBudgetCents - spentCents
                : 0;

            final plannedEntries = ExpenseCategory.values
                .map((category) {
                  final catSummary = summary?.categorySummaries[category];
                  return PlannedVsActualEntry(
                    category: category,
                    plannedCents:
                        catSummary?.capCents ?? (caps[category]?.capCents ?? 0),
                    actualCents: catSummary?.spentCents ?? 0,
                    utilizationBps: catSummary?.utilizationBps ?? 0,
                  );
                })
                .toList(growable: false);

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Monthly Budgets',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            MonthKeyUtils.formatReadableMonth(monthKey),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Previous month',
                      onPressed: () => ref
                          .read(selectedMonthKeyProvider.notifier)
                          .previousMonth(),
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    IconButton(
                      tooltip: 'Next month',
                      onPressed: () => ref
                          .read(selectedMonthKeyProvider.notifier)
                          .nextMonth(),
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => ref
                          .read(budgetCapActionsProvider.notifier)
                          .copyFromPreviousMonth(monthKey),
                      icon: const Icon(Icons.copy_all_rounded, size: 18),
                      label: const Text('Copy Prev'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => _editOverallCap(
                    monthKey: monthKey,
                    currentCapCents: overallCap?.capCents ?? 0,
                    currentThresholdBps:
                        overallCap?.warningThresholdBps ??
                        AppConfig.defaultWarningThresholdBps,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: brand.heroBackground,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  overallCap != null && overallCap.capCents > 0
                                      ? 'Overall Monthly Budget Limit'
                                      : 'Combined Category Allocation',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: brand.heroForeground.withValues(
                                      alpha: 0.85,
                                    ),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  effectiveBudgetCents > 0
                                      ? CurrencyFormatter.formatMinorUnits(
                                          effectiveBudgetCents,
                                        )
                                      : 'Tap to set monthly cap',
                                  style: theme.textTheme.headlineMedium
                                      ?.copyWith(
                                        color: brand.heroForeground,
                                        fontWeight: FontWeight.w800,
                                        fontFeatures: const <FontFeature>[
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: brand.heroChipBackground,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(
                                    Icons.edit_rounded,
                                    size: 14,
                                    color: brand.heroForeground,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    overallCap != null &&
                                            overallCap.capCents > 0
                                        ? 'Edit Cap'
                                        : 'Set Overall',
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                          color: brand.heroForeground,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (summary != null &&
                            effectiveBudgetCents > 0) ...<Widget>[
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              minHeight: 7,
                              value: (spentCents / effectiveBudgetCents).clamp(
                                0.0,
                                1.0,
                              ),
                              backgroundColor: brand.heroForeground.withValues(
                                alpha: 0.16,
                              ),
                              color: remainingCents < 0
                                  ? brand.dangerAccent
                                  : brand.heroForeground,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Text(
                                'Spent: ${CurrencyFormatter.formatMinorUnits(spentCents)}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: brand.heroForeground.withValues(
                                    alpha: 0.9,
                                  ),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                remainingCents >= 0
                                    ? 'Remaining: ${CurrencyFormatter.formatMinorUnits(remainingCents)}'
                                    : 'Exceeded: ${CurrencyFormatter.formatMinorUnits(remainingCents.abs())}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: remainingCents < 0
                                      ? brand.dangerAccent
                                      : brand.heroForeground,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (summary != null && summary.hasAnyAlert) ...<Widget>[
                  const SizedBox(height: 12),
                  BudgetAlertBanner(summary: summary),
                ],
                const SizedBox(height: 16),
                Text(
                  'Category Spending Limits (${ExpenseCategory.values.length})',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                for (final category in ExpenseCategory.values) ...<Widget>[
                  _BudgetCapTile(
                    category: category,
                    capCents: caps[category]?.capCents ?? 0,
                    thresholdBps:
                        caps[category]?.warningThresholdBps ??
                        AppConfig.defaultWarningThresholdBps,
                    summary: summary?.categorySummaries[category],
                    onTap: () => _editCap(
                      monthKey: monthKey,
                      category: category,
                      currentCapCents: caps[category]?.capCents ?? 0,
                      currentThresholdBps:
                          caps[category]?.warningThresholdBps ??
                          AppConfig.defaultWarningThresholdBps,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Planned vs. Actual Spending',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Compare category spending caps against actual expenses recorded in ${MonthKeyUtils.formatReadableMonth(monthKey)}.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        PlannedVsActualComparisonList(entries: plannedEntries),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) =>
              Center(child: Text('Error loading caps: $error')),
        ),
      ),
    );
  }
}

class _BudgetCapTile extends StatelessWidget {
  const _BudgetCapTile({
    required this.category,
    required this.capCents,
    required this.thresholdBps,
    required this.onTap,
    this.summary,
  });

  final ExpenseCategory category;
  final int capCents;
  final int thresholdBps;
  final CategoryBudgetSummary? summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final brand = context.brandColors;
    final theme = Theme.of(context);
    final (Color accent, Color container) = brand.colorsForCategory(category);
    final icon = CategoryVisuals.iconForExpenseCategory(category);
    final spentCents = summary?.spentCents ?? 0;
    final isExceeded =
        summary?.alertLevel == BudgetAlertLevel.exceeded ||
        summary?.alertLevel == BudgetAlertLevel.reached;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              CircleAvatar(
                radius: 22,
                backgroundColor: container,
                child: Icon(icon, color: accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      category.label,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      capCents > 0
                          ? 'Spent ${CurrencyFormatter.formatMinorUnits(spentCents)} • Alert at ${thresholdBps ~/ 100}%'
                          : spentCents > 0
                          ? 'Spent ${CurrencyFormatter.formatMinorUnits(spentCents)} • No cap set'
                          : 'Tap to configure monthly cap',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isExceeded
                            ? brand.dangerAccent
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    capCents > 0
                        ? CurrencyFormatter.formatMinorUnits(capCents)
                        : 'Unset',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: capCents > 0
                          ? theme.colorScheme.onSurface
                          : theme.colorScheme.onSurfaceVariant,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Icon(
                    Icons.edit_rounded,
                    size: 16,
                    color: theme.colorScheme.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditBudgetThresholdDialog extends StatefulWidget {
  const _EditBudgetThresholdDialog({
    required this.title,
    required this.amountLabel,
    required this.hintText,
    required this.currentCapCents,
    required this.currentThresholdBps,
    required this.onSave,
  });

  final String title;
  final String amountLabel;
  final String hintText;
  final int currentCapCents;
  final int currentThresholdBps;
  final Future<void> Function(int capCents, int thresholdBps) onSave;

  @override
  State<_EditBudgetThresholdDialog> createState() =>
      _EditBudgetThresholdDialogState();
}

class _EditBudgetThresholdDialogState
    extends State<_EditBudgetThresholdDialog> {
  late final TextEditingController _capController;
  late int _thresholdPercent;
  var _isSaving = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _capController = TextEditingController(
      text: widget.currentCapCents > 0
          ? CurrencyFormatter.formatInputMajor(widget.currentCapCents)
          : '',
    );
    _thresholdPercent = (widget.currentThresholdBps / 100).round().clamp(
      50,
      100,
    );
  }

  @override
  void dispose() {
    _capController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) {
      return;
    }
    final raw = _capController.text.trim();
    final parsedCents = raw.isEmpty
        ? 0
        : CurrencyFormatter.parseMajorToMinorUnits(raw);
    if (parsedCents == null || parsedCents < 0) {
      setState(() => _errorText = 'Enter a valid non-negative amount.');
      return;
    }

    setState(() {
      _isSaving = true;
      _errorText = null;
    });
    try {
      await widget.onSave(parsedCents, _thresholdPercent * 100);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _errorText = 'Could not save budget cap: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextField(
            controller: _capController,
            enabled: !_isSaving,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: widget.amountLabel,
              hintText: widget.hintText,
              errorText: _errorText,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Warning Alert Threshold: $_thresholdPercent%',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          Slider(
            value: _thresholdPercent.toDouble(),
            min: 50,
            max: 100,
            divisions: 10,
            label: '$_thresholdPercent%',
            onChanged: _isSaving
                ? null
                : (value) => setState(() => _thresholdPercent = value.round()),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save'),
        ),
      ],
    );
  }
}
