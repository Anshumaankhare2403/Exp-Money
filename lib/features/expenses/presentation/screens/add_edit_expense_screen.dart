import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/theme/app_theme.dart';
import 'package:exp_money/core/utils/currency_formatter.dart';
import 'package:exp_money/core/utils/month_key_utils.dart';
import 'package:exp_money/features/expenses/domain/entities/expense.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';
import 'package:exp_money/features/expenses/presentation/providers/expense_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddEditExpenseScreen extends ConsumerStatefulWidget {
  const AddEditExpenseScreen({
    required this.initialMonthKey,
    this.existingExpense,
    super.key,
  });

  final String initialMonthKey;
  final Expense? existingExpense;

  @override
  ConsumerState<AddEditExpenseScreen> createState() =>
      _AddEditExpenseScreenState();
}

class _AddEditExpenseScreenState extends ConsumerState<AddEditExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;

  late ExpenseCategory _selectedCategory;
  late DateTime _selectedDate;
  var _isSaving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingExpense;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _amountController = TextEditingController(
      text: existing != null
          ? CurrencyFormatter.formatInputMajor(existing.amountCents)
          : '',
    );
    _noteController = TextEditingController(text: existing?.note ?? '');
    _selectedCategory = existing?.category ?? ExpenseCategory.fixed;

    if (existing != null) {
      _selectedDate = MonthKeyUtils.parseExpenseDate(existing.expenseDate);
    } else {
      final now = DateTime.now();
      final currentMonth = MonthKeyUtils.fromDateTime(now);
      _selectedDate = widget.initialMonthKey == currentMonth
          ? now
          : MonthKeyUtils.parseMonthKey(widget.initialMonthKey);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false) || _isSaving) {
      return;
    }

    final amountCents = CurrencyFormatter.parseMajorToMinorUnits(
      _amountController.text,
    );
    if (amountCents == null || amountCents <= 0) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      final notifier = ref.read(expenseActionsProvider.notifier);
      final expenseDate = MonthKeyUtils.formatExpenseDate(_selectedDate);
      final existing = widget.existingExpense;

      if (existing == null) {
        await notifier.addExpense(
          category: _selectedCategory,
          title: _titleController.text,
          amountCents: amountCents,
          expenseDate: expenseDate,
          note: _noteController.text,
        );
      } else {
        await notifier.updateExpense(
          original: existing,
          category: _selectedCategory,
          title: _titleController.text,
          amountCents: amountCents,
          expenseDate: expenseDate,
          note: _noteController.text,
        );
      }

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingExpense != null;
    final formattedDate = MonthKeyUtils.formatExpenseDate(_selectedDate);
    final brand = context.brandColors;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Expense' : 'Log Expense',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Row(
              children: <Widget>[
                for (
                  var i = 0;
                  i < ExpenseCategory.values.length;
                  i++
                ) ...<Widget>[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _CategoryChoiceCard(
                      category: ExpenseCategory.values[i],
                      selected: _selectedCategory == ExpenseCategory.values[i],
                      onTap: () => setState(
                        () => _selectedCategory = ExpenseCategory.values[i],
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: brand.heroBackground.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(22),
              ),
              child: TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixText: '${AppConfig.defaultCurrencySymbol} ',
                  hintText: '0.00',
                ),
                validator: (value) {
                  final parsed = CurrencyFormatter.parseMajorToMinorUnits(
                    value ?? '',
                  );
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a valid amount greater than 0';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _titleController,
              maxLength: AppConfig.maxExpenseTitleLength,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'e.g., Rent, Coffee, Auto repair',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter an expense title';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                leading: CircleAvatar(
                  backgroundColor: brand.heroChipBackground,
                  child: Icon(
                    Icons.calendar_today_rounded,
                    size: 18,
                    color: brand.heroForeground,
                  ),
                ),
                title: const Text('Expense Date'),
                subtitle: Text(
                  formattedDate,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: _pickDate,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteController,
              maxLength: AppConfig.maxExpenseNoteLength,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: _isSaving ? null : _submit,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_rounded),
              label: Text(isEditing ? 'Update Expense' : 'Save Expense'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChoiceCard extends StatelessWidget {
  const _CategoryChoiceCard({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final ExpenseCategory category;
  final bool selected;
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

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? container : theme.cardTheme.color,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? accent : brand.cardBorder,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: <Widget>[
            Icon(icon, color: accent, size: 22),
            const SizedBox(height: 6),
            Text(
              category.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: selected ? accent : theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
