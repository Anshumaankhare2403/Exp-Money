import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/providers/core_providers.dart';
import 'package:exp_money/core/theme/app_theme.dart';
import 'package:exp_money/core/utils/currency_formatter.dart';
import 'package:exp_money/core/utils/month_key_utils.dart';
import 'package:exp_money/features/budgets/presentation/providers/budget_providers.dart';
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
  Future<void> _editCap({
    required String monthKey,
    required ExpenseCategory category,
    required int currentCapCents,
    required int currentThresholdBps,
  }) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _EditBudgetCapDialog(
        monthKey: monthKey,
        category: category,
        currentCapCents: currentCapCents,
        currentThresholdBps: currentThresholdBps,
      ),
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${category.label} budget cap updated.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final monthKey = ref.watch(selectedMonthKeyProvider);
    final capsAsync = ref.watch(monthlyBudgetCapsProvider(monthKey));
    final brand = context.brandColors;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: capsAsync.when(
          data: (caps) {
            final totalCapCents = caps.values.fold<int>(
              0,
              (sum, item) => sum + item.capCents,
            );

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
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
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: brand.heroBackground,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Total Monthly Allocation',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: brand.heroForeground.withValues(
                                alpha: 0.85,
                              ),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            CurrencyFormatter.formatMinorUnits(totalCapCents),
                            style: theme.textTheme.headlineMedium?.copyWith(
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
                        child: Text(
                          '${ExpenseCategory.values.length} Categories',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: brand.heroForeground,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                for (final category in ExpenseCategory.values) ...<Widget>[
                  _BudgetCapTile(
                    category: category,
                    capCents: caps[category]?.capCents ?? 0,
                    thresholdBps:
                        caps[category]?.warningThresholdBps ??
                        AppConfig.defaultWarningThresholdBps,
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
  });

  final ExpenseCategory category;
  final int capCents;
  final int thresholdBps;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final brand = context.brandColors;
    final theme = Theme.of(context);
    final (Color accent, Color container) = brand.colorsForCategory(category);
    final icon = switch (category) {
      ExpenseCategory.fixed => Icons.home_work_rounded,
      ExpenseCategory.fun => Icons.celebration_rounded,
      ExpenseCategory.unexpected => Icons.bolt_rounded,
    };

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
                          ? 'Alert at ${thresholdBps ~/ 100}% spent'
                          : 'Tap to configure monthly cap',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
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

class _EditBudgetCapDialog extends ConsumerStatefulWidget {
  const _EditBudgetCapDialog({
    required this.monthKey,
    required this.category,
    required this.currentCapCents,
    required this.currentThresholdBps,
  });

  final String monthKey;
  final ExpenseCategory category;
  final int currentCapCents;
  final int currentThresholdBps;

  @override
  ConsumerState<_EditBudgetCapDialog> createState() =>
      _EditBudgetCapDialogState();
}

class _EditBudgetCapDialogState extends ConsumerState<_EditBudgetCapDialog> {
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
      await ref
          .read(budgetCapActionsProvider.notifier)
          .saveCap(
            monthKey: widget.monthKey,
            category: widget.category,
            capCents: parsedCents,
            warningThresholdBps: _thresholdPercent * 100,
          );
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
      title: Text('${widget.category.label} Budget Cap'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextField(
            controller: _capController,
            enabled: !_isSaving,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Monthly Cap (${AppConfig.defaultCurrencySymbol})',
              hintText: '0.00 to disable cap',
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
