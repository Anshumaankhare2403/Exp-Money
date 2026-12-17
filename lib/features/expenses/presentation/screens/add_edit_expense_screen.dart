import 'dart:io';

import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/settings/user_profile_type.dart';
import 'package:exp_money/core/theme/app_theme.dart';
import 'package:exp_money/core/utils/currency_formatter.dart';
import 'package:exp_money/core/utils/month_key_utils.dart';
import 'package:exp_money/core/widgets/category_visuals.dart';
import 'package:exp_money/features/auth/presentation/providers/auth_providers.dart';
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
  String? _receiptPath;
  var _clearReceiptPath = false;
  var _isSaving = false;
  var _isPickingReceipt = false;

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
    final userType =
        ref.read(activeUserProfileTypeProvider).value ??
        UserProfileType.workingProfessional;
    _selectedCategory =
        existing?.category ??
        (userType == UserProfileType.student
            ? ExpenseCategory.food
            : ExpenseCategory.fixed);
    _receiptPath = existing?.receiptPath;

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

  Future<void> _pickReceipt() async {
    if (_isPickingReceipt || _isSaving) {
      return;
    }
    setState(() => _isPickingReceipt = true);
    try {
      final savedPath = await ref
          .read(expenseActionsProvider.notifier)
          .pickAndSaveReceiptImage();
      if (!mounted) {
        return;
      }
      if (savedPath != null) {
        setState(() {
          _receiptPath = savedPath;
          _clearReceiptPath = false;
        });
      }
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(content: Text('Could not attach receipt: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _isPickingReceipt = false);
      }
    }
  }

  void _removeReceipt() {
    setState(() {
      _receiptPath = null;
      _clearReceiptPath = true;
    });
  }

  void _previewReceipt(String path) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: <Widget>[
            InteractiveViewer(
              maxScale: 4,
              child: Image.file(File(path), fit: BoxFit.contain),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton.filledTonal(
                onPressed: () => Navigator.of(dialogContext).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete() async {
    final existing = widget.existingExpense;
    if (existing == null || _isSaving) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete expense?'),
        content: Text(
          'Remove "${existing.title}" (${CurrencyFormatter.formatMinorUnits(existing.amountCents)})?',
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
    if (confirmed != true || !mounted) {
      return;
    }
    setState(() => _isSaving = true);
    try {
      await ref.read(expenseActionsProvider.notifier).deleteExpense(existing);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete expense: $error')),
      );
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
          receiptPath: _receiptPath,
        );
      } else {
        await notifier.updateExpense(
          original: existing,
          category: _selectedCategory,
          title: _titleController.text,
          amountCents: amountCents,
          expenseDate: expenseDate,
          note: _noteController.text,
          receiptPath: _receiptPath,
          clearReceiptPath: _clearReceiptPath && _receiptPath == null,
        );
      }

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save expense: $error')),
        );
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
    final userType =
        ref.watch(activeUserProfileTypeProvider).value ??
        UserProfileType.workingProfessional;
    final brand = context.brandColors;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Expense' : 'Log Expense',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: <Widget>[
          if (isEditing)
            IconButton(
              tooltip: 'Delete expense',
              onPressed: _isSaving ? null : _confirmDelete,
              icon: Icon(
                Icons.delete_outline_rounded,
                color: brand.dangerAccent,
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            LayoutBuilder(
              builder: (context, constraints) {
                final cardWidth = (constraints.maxWidth - 16) / 3;
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final category in ExpenseCategory.values)
                      SizedBox(
                        width: cardWidth,
                        child: _CategoryChoiceCard(
                          category: category,
                          selected: _selectedCategory == category,
                          onTap: () =>
                              setState(() => _selectedCategory = category),
                        ),
                      ),
                  ],
                );
              },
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
              decoration: InputDecoration(
                labelText: 'Description / Title',
                hintText: userType.expenseHint,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter an expense description';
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
                hintText: 'Extra transaction details, merchant, tags',
              ),
            ),
            const SizedBox(height: 12),
            _ReceiptSectionCard(
              receiptPath: _receiptPath,
              isPicking: _isPickingReceipt,
              onPick: _pickReceipt,
              onRemove: _removeReceipt,
              onPreview: _previewReceipt,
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

class _ReceiptSectionCard extends StatelessWidget {
  const _ReceiptSectionCard({
    required this.receiptPath,
    required this.isPicking,
    required this.onPick,
    required this.onRemove,
    required this.onPreview,
  });

  final String? receiptPath;
  final bool isPicking;
  final VoidCallback onPick;
  final VoidCallback onRemove;
  final ValueChanged<String> onPreview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = context.brandColors;
    final path = receiptPath;
    final fileExists =
        path != null && path.isNotEmpty && File(path).existsSync();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.receipt_long_rounded,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Receipt Photo (optional)',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (fileExists) ...<Widget>[
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => onPreview(path),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Stack(
                    children: <Widget>[
                      Image.file(
                        File(path),
                        height: 168,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                      Positioned(
                        right: 8,
                        bottom: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            'Tap to zoom',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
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
                    child: OutlinedButton.icon(
                      onPressed: isPicking ? null : onPick,
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: const Text('Replace'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: isPicking ? null : onRemove,
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: brand.dangerAccent,
                      ),
                      label: Text(
                        'Remove',
                        style: TextStyle(color: brand.dangerAccent),
                      ),
                    ),
                  ),
                ],
              ),
            ] else if (path != null && path.isNotEmpty) ...<Widget>[
              Text(
                'Receipt file stored on original device ($path)',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: isPicking ? null : onPick,
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: const Text('Attach New'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: isPicking ? null : onRemove,
                      icon: const Icon(Icons.close_rounded, size: 18),
                      label: const Text('Clear'),
                    ),
                  ),
                ],
              ),
            ] else
              OutlinedButton.icon(
                onPressed: isPicking ? null : onPick,
                icon: isPicking
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add_photo_alternate_outlined),
                label: Text(
                  isPicking ? 'Loading photo...' : 'Attach Receipt Photo',
                ),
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
    final icon = CategoryVisuals.iconForExpenseCategory(category);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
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
            const SizedBox(height: 5),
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
