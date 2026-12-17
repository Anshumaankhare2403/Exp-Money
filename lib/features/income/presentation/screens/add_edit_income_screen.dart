import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/settings/user_profile_type.dart';
import 'package:exp_money/core/theme/app_theme.dart';
import 'package:exp_money/core/utils/currency_formatter.dart';
import 'package:exp_money/core/utils/month_key_utils.dart';
import 'package:exp_money/core/widgets/category_visuals.dart';
import 'package:exp_money/features/auth/presentation/providers/auth_providers.dart';
import 'package:exp_money/features/income/domain/entities/income.dart';
import 'package:exp_money/features/income/domain/entities/income_category.dart';
import 'package:exp_money/features/income/domain/entities/income_source.dart';
import 'package:exp_money/features/income/presentation/providers/income_providers.dart';
import 'package:exp_money/features/income/presentation/widgets/income_sources_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Screen for creating, editing, or deleting an income entry.
class AddEditIncomeScreen extends ConsumerStatefulWidget {
  const AddEditIncomeScreen({
    super.key,
    this.existingIncome,
    this.initialMonthKey,
  });

  final Income? existingIncome;
  final String? initialMonthKey;

  @override
  ConsumerState<AddEditIncomeScreen> createState() =>
      _AddEditIncomeScreenState();
}

class _AddEditIncomeScreenState extends ConsumerState<AddEditIncomeScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _sourceNameController;
  late final TextEditingController _noteController;

  late IncomeCategory _selectedCategory;
  late DateTime _selectedDate;
  int? _selectedSourceId;
  var _isSaving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingIncome;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _amountController = TextEditingController(
      text: existing != null
          ? CurrencyFormatter.formatInputMajor(existing.amountCents)
          : '',
    );
    _sourceNameController = TextEditingController(
      text: existing?.sourceName ?? '',
    );
    _noteController = TextEditingController(text: existing?.note ?? '');
    final userType =
        ref.read(activeUserProfileTypeProvider).value ??
        UserProfileType.workingProfessional;
    _selectedCategory =
        existing?.category ??
        (userType == UserProfileType.student
            ? IncomeCategory.gift
            : IncomeCategory.salary);
    _selectedSourceId = existing?.sourceId;

    if (existing != null) {
      _selectedDate = MonthKeyUtils.parseExpenseDate(existing.incomeDate);
    } else if (widget.initialMonthKey != null &&
        MonthKeyUtils.isValidMonthKey(widget.initialMonthKey!)) {
      final now = DateTime.now();
      final currentMonth = MonthKeyUtils.fromDateTime(now);
      if (widget.initialMonthKey == currentMonth) {
        _selectedDate = now;
      } else {
        _selectedDate = MonthKeyUtils.parseMonthKey(widget.initialMonthKey!);
      }
    } else {
      _selectedDate = DateTime.now();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _sourceNameController.dispose();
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

  void _selectSource(IncomeSource source) {
    setState(() {
      _selectedSourceId = source.id;
      _selectedCategory = source.category;
      _sourceNameController.text = source.name;
      if (_titleController.text.trim().isEmpty) {
        _titleController.text = source.name;
      }
    });
  }

  Future<void> _addNewSource() async {
    final created = await showAddIncomeSourceDialog(context);
    if (created != null && mounted) {
      _selectSource(created);
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false) || _isSaving) {
      return;
    }

    final amountCents = CurrencyFormatter.parseMajorToMinorUnits(
      _amountController.text,
    );
    if (amountCents == null || amountCents <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid amount greater than zero.'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final notifier = ref.read(incomeActionsProvider.notifier);
      final incomeDate = MonthKeyUtils.formatExpenseDate(_selectedDate);
      final sourceName = _sourceNameController.text.trim().isEmpty
          ? _selectedCategory.label
          : _sourceNameController.text.trim();
      final existing = widget.existingIncome;

      if (existing == null) {
        await notifier.addIncome(
          category: _selectedCategory,
          sourceId: _selectedSourceId,
          sourceName: sourceName,
          title: _titleController.text,
          amountCents: amountCents,
          incomeDate: incomeDate,
          note: _noteController.text,
        );
      } else {
        await notifier.updateIncome(
          original: existing,
          category: _selectedCategory,
          sourceId: _selectedSourceId,
          sourceName: sourceName,
          title: _titleController.text,
          amountCents: amountCents,
          incomeDate: incomeDate,
          note: _noteController.text,
        );
      }

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to save income: $error')));
    }
  }

  Future<void> _confirmDelete() async {
    final existing = widget.existingIncome;
    if (existing == null || _isSaving) {
      return;
    }

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete income record?'),
        content: Text(
          'Remove "${existing.title}" (${CurrencyFormatter.formatMinorUnits(existing.amountCents)}) from local history?',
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

    if (shouldDelete != true || !mounted) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      await ref.read(incomeActionsProvider.notifier).deleteIncome(existing);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(content: Text('Failed to delete income: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingIncome != null;
    final theme = Theme.of(context);
    final brand = theme.extension<AppBrandColors>() ?? AppBrandColors.light;
    final userType =
        ref.watch(activeUserProfileTypeProvider).value ??
        UserProfileType.workingProfessional;
    final isStudent = userType == UserProfileType.student;
    final sourcesAsync = ref.watch(incomeSourcesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing
              ? 'Edit Income'
              : (isStudent ? 'Add Allowance / Income' : 'Add Income'),
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Manage income sources',
            onPressed: _isSaving ? null : () => showIncomeSourcesSheet(context),
            icon: const Icon(Icons.account_balance_wallet_outlined),
          ),
          if (isEditing)
            IconButton(
              tooltip: 'Delete income',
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
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: <Widget>[
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              autofocus: !isEditing,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: brand.incomeAccent,
              ),
              decoration: const InputDecoration(
                labelText: 'Amount (${AppConfig.defaultCurrencySymbol})',
                hintText: '0.00',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
              validator: (value) {
                final parsed = CurrencyFormatter.parseMajorToMinorUnits(
                  value ?? '',
                );
                if (parsed == null || parsed <= 0) {
                  return 'Enter a positive amount (max 2 decimals)';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Saved Income Sources',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _isSaving ? null : _addNewSource,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('New Source'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            sourcesAsync.when(
              data: (sources) => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final source in sources)
                    ChoiceChip(
                      avatar: Icon(
                        CategoryVisuals.iconForIncomeCategory(source.category),
                        size: 16,
                      ),
                      label: Text(source.name),
                      selected: _selectedSourceId == source.id,
                      onSelected: _isSaving
                          ? null
                          : (_) => _selectSource(source),
                    ),
                ],
              ),
              loading: () => const LinearProgressIndicator(minHeight: 2),
              error: (_, _) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 16),
            if (isStudent && !isEditing) ...<Widget>[
              Text(
                'Student Quick Presets',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final preset
                      in const <
                        ({
                          String label,
                          IconData icon,
                          IncomeCategory category,
                          String sourceName,
                          String defaultTitle,
                        })
                      >[
                        (
                          label: 'Pocket Money',
                          icon: Icons.savings_outlined,
                          category: IncomeCategory.gift,
                          sourceName: 'Family Allowance',
                          defaultTitle: 'Monthly Pocket Money',
                        ),
                        (
                          label: 'Scholarship / Stipend',
                          icon: Icons.school_outlined,
                          category: IncomeCategory.other,
                          sourceName: 'Scholarship / Stipend',
                          defaultTitle: 'Monthly Stipend',
                        ),
                        (
                          label: 'Part-Time / Internship',
                          icon: Icons.laptop_mac_outlined,
                          category: IncomeCategory.freelance,
                          sourceName: 'Internship / Part-Time',
                          defaultTitle: 'Internship Stipend',
                        ),
                      ])
                    ActionChip(
                      avatar: Icon(preset.icon, size: 16),
                      label: Text(preset.label),
                      onPressed: _isSaving
                          ? null
                          : () => setState(() {
                              _selectedCategory = preset.category;
                              _selectedSourceId = null;
                              _sourceNameController.text = preset.sourceName;
                              if (_titleController.text.trim().isEmpty) {
                                _titleController.text = preset.defaultTitle;
                              }
                            }),
                    ),
                ],
              ),
              const SizedBox(height: 16),
            ],
            Text(
              'Income Category',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final category in IncomeCategory.values)
                  ChoiceChip(
                    avatar: Icon(
                      CategoryVisuals.iconForIncomeCategory(category),
                      size: 16,
                      color: _selectedCategory == category
                          ? brand.incomeAccent
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    label: Text(category.label),
                    selected: _selectedCategory == category,
                    onSelected: _isSaving
                        ? null
                        : (_) => setState(() => _selectedCategory = category),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              maxLength: AppConfig.maxExpenseTitleLength,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Title / Description',
                hintText: userType.incomeHint,
                prefixIcon: const Icon(Icons.description_outlined),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a title';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _sourceNameController,
              maxLength: AppConfig.maxExpenseTitleLength,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Source / Payer (optional)',
                hintText: 'Defaults to selected source or category',
                prefixIcon: Icon(Icons.storefront_outlined),
              ),
              onChanged: (value) {
                if (_selectedSourceId != null) {
                  setState(() => _selectedSourceId = null);
                }
              },
            ),
            const SizedBox(height: 12),
            InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Income Date',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      MonthKeyUtils.formatExpenseDate(_selectedDate),
                      style: theme.textTheme.bodyLarge,
                    ),
                    const Icon(Icons.edit_calendar_outlined, size: 18),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _noteController,
              maxLength: AppConfig.maxExpenseNoteLength,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'Bonus details, invoice number, etc.',
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_rounded),
              label: Text(isEditing ? 'Update Income' : 'Save Income'),
            ),
          ],
        ),
      ),
    );
  }
}
