import 'package:exp_money/core/config/app_config.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Expense' : 'Log Expense'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            SegmentedButton<ExpenseCategory>(
              segments: <ButtonSegment<ExpenseCategory>>[
                for (final category in ExpenseCategory.values)
                  ButtonSegment<ExpenseCategory>(
                    value: category,
                    label: Text(category.label),
                  ),
              ],
              selected: <ExpenseCategory>{_selectedCategory},
              onSelectionChanged: (selection) {
                setState(() => _selectedCategory = selection.first);
              },
            ),
            const SizedBox(height: 16),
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
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Amount (${AppConfig.defaultCurrencySymbol})',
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
            const SizedBox(height: 12),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              shape: RoundedRectangleBorder(
                side: BorderSide(color: Theme.of(context).colorScheme.outline),
                borderRadius: BorderRadius.circular(4),
              ),
              leading: const Icon(Icons.calendar_today_outlined),
              title: const Text('Date'),
              subtitle: Text(formattedDate),
              onTap: _pickDate,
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
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _isSaving ? null : _submit,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check),
              label: Text(isEditing ? 'Update Expense' : 'Save Expense'),
            ),
          ],
        ),
      ),
    );
  }
}
