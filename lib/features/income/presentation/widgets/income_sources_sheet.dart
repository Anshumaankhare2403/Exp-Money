import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/theme/app_theme.dart';
import 'package:exp_money/core/widgets/category_visuals.dart';
import 'package:exp_money/features/income/domain/entities/income_category.dart';
import 'package:exp_money/features/income/domain/entities/income_source.dart';
import 'package:exp_money/features/income/presentation/providers/income_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Opens a dialog to create and save a reusable [IncomeSource].
Future<IncomeSource?> showAddIncomeSourceDialog(BuildContext context) {
  return showDialog<IncomeSource>(
    context: context,
    builder: (_) => const _AddIncomeSourceDialog(),
  );
}

/// Opens the Income Sources manager modal bottom sheet.
Future<void> showIncomeSourcesSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => const IncomeSourcesSheet(),
  );
}

class _AddIncomeSourceDialog extends ConsumerStatefulWidget {
  const _AddIncomeSourceDialog();

  @override
  ConsumerState<_AddIncomeSourceDialog> createState() =>
      _AddIncomeSourceDialogState();
}

class _AddIncomeSourceDialogState
    extends ConsumerState<_AddIncomeSourceDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  var _selectedCategory = IncomeCategory.salary;
  var _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false) || _isSaving) {
      return;
    }
    setState(() => _isSaving = true);
    try {
      final created = await ref
          .read(incomeActionsProvider.notifier)
          .addIncomeSource(
            name: _nameController.text.trim(),
            category: _selectedCategory,
          );
      if (mounted) {
        Navigator.of(context).pop(created);
      }
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not add income source: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Text('New Income Source'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextFormField(
                controller: _nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                maxLength: AppConfig.maxExpenseTitleLength,
                decoration: const InputDecoration(
                  labelText: 'Source name',
                  hintText: 'e.g., Acme Corp Salary, Upwork',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter an income source name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              Text(
                'Category',
                style: theme.textTheme.labelLarge?.copyWith(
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
                      ),
                      label: Text(category.label),
                      selected: _selectedCategory == category,
                      onSelected: _isSaving
                          ? null
                          : (_) => setState(() => _selectedCategory = category),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _submit,
          child: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save Source'),
        ),
      ],
    );
  }
}

/// Modal view to inspect, create, and delete saved income sources.
class IncomeSourcesSheet extends ConsumerWidget {
  const IncomeSourcesSheet({super.key});

  Future<void> _deleteSource(
    BuildContext context,
    WidgetRef ref,
    IncomeSource source,
  ) async {
    final id = source.id;
    if (id == null) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete income source?'),
        content: Text(
          'Remove "${source.name}" from quick selectors? Existing income entries will keep their recorded source name.',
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
    if (confirmed != true) {
      return;
    }
    try {
      await ref.read(incomeActionsProvider.notifier).deleteIncomeSource(id);
    } on Object catch (error) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not remove source: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final brand = theme.extension<AppBrandColors>() ?? AppBrandColors.light;
    final sourcesAsync = ref.watch(incomeSourcesProvider);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.78,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Income Sources',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Organize salary, business, freelance & recurring payers.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: () => showAddIncomeSourceDialog(context),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Flexible(
              child: sourcesAsync.when(
                data: (sources) {
                  if (sources.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No income sources saved yet. Tap Add to create one.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    itemCount: sources.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final source = sources[index];
                      return Card(
                        child: ListTile(
                          leading: Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: brand.incomeContainer,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              CategoryVisuals.iconForIncomeCategory(
                                source.category,
                              ),
                              color: brand.incomeAccent,
                            ),
                          ),
                          title: Text(
                            source.name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            source.isSystem
                                ? '${source.category.label} • Built-in'
                                : source.category.label,
                          ),
                          trailing: source.isSystem
                              ? Icon(
                                  Icons.verified_outlined,
                                  size: 18,
                                  color: theme.colorScheme.onSurfaceVariant,
                                )
                              : IconButton(
                                  tooltip: 'Delete source',
                                  onPressed: () =>
                                      _deleteSource(context, ref, source),
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    color: brand.dangerAccent,
                                  ),
                                ),
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (error, _) => Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Unable to load income sources: $error'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
