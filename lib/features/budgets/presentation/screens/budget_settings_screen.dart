import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/providers/core_providers.dart';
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
    final capController = TextEditingController(
      text: currentCapCents > 0
          ? CurrencyFormatter.formatInputMajor(currentCapCents)
          : '',
    );
    var thresholdPercent = (currentThresholdBps / 100).round().clamp(10, 100);

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('${category.label} Budget Cap'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextField(
                controller: capController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Monthly Cap (${AppConfig.defaultCurrencySymbol})',
                  hintText: '0.00 to disable cap',
                ),
              ),
              const SizedBox(height: 16),
              Text('Warning Alert Threshold: $thresholdPercent%'),
              Slider(
                value: thresholdPercent.toDouble(),
                min: 50,
                max: 100,
                divisions: 10,
                label: '$thresholdPercent%',
                onChanged: (value) {
                  setDialogState(() => thresholdPercent = value.round());
                },
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final raw = capController.text.trim();
                final parsedCents = raw.isEmpty
                    ? 0
                    : CurrencyFormatter.parseMajorToMinorUnits(raw);
                if (parsedCents == null) {
                  return;
                }
                await ref
                    .read(budgetCapActionsProvider.notifier)
                    .saveCap(
                      monthKey: monthKey,
                      category: category,
                      capCents: parsedCents,
                      warningThresholdBps: thresholdPercent * 100,
                    );
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop(true);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    capController.dispose();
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

    return Scaffold(
      appBar: AppBar(
        title: Text('Budgets • ${MonthKeyUtils.formatReadableMonth(monthKey)}'),
        actions: <Widget>[
          TextButton.icon(
            onPressed: () => ref
                .read(budgetCapActionsProvider.notifier)
                .copyFromPreviousMonth(monthKey),
            icon: const Icon(Icons.copy_all_outlined),
            label: const Text('Copy Prev'),
          ),
        ],
      ),
      body: capsAsync.when(
        data: (caps) => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: ExpenseCategory.values.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final category = ExpenseCategory.values[index];
            final cap = caps[category];
            final capCents = cap?.capCents ?? 0;
            final thresholdBps =
                cap?.warningThresholdBps ??
                AppConfig.defaultWarningThresholdBps;

            return Card.outlined(
              child: ListTile(
                title: Text(category.label),
                subtitle: Text(
                  capCents > 0
                      ? 'Cap: ${CurrencyFormatter.formatMinorUnits(capCents)} • Alert at ${thresholdBps ~/ 100}%'
                      : 'No monthly cap set',
                ),
                trailing: const Icon(Icons.edit_outlined),
                onTap: () => _editCap(
                  monthKey: monthKey,
                  category: category,
                  currentCapCents: capCents,
                  currentThresholdBps: thresholdBps,
                ),
              ),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error loading caps: $error')),
      ),
    );
  }
}
