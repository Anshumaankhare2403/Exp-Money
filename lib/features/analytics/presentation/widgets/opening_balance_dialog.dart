import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/settings/user_profile_type.dart';
import 'package:exp_money/core/utils/currency_formatter.dart';
import 'package:exp_money/features/analytics/presentation/providers/analytics_providers.dart';
import 'package:exp_money/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Opens a modal dialog to configure the starting wallet/bank balance.
Future<bool?> showOpeningBalanceDialog(
  BuildContext context, {
  required int currentOpeningBalanceCents,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => _OpeningBalanceDialog(
      currentOpeningBalanceCents: currentOpeningBalanceCents,
    ),
  );
}

class _OpeningBalanceDialog extends ConsumerStatefulWidget {
  const _OpeningBalanceDialog({required this.currentOpeningBalanceCents});

  final int currentOpeningBalanceCents;

  @override
  ConsumerState<_OpeningBalanceDialog> createState() =>
      _OpeningBalanceDialogState();
}

class _OpeningBalanceDialogState extends ConsumerState<_OpeningBalanceDialog> {
  late final TextEditingController _amountController;
  var _isSaving = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.currentOpeningBalanceCents > 0
          ? CurrencyFormatter.formatInputMajor(
              widget.currentOpeningBalanceCents,
            )
          : '',
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) {
      return;
    }
    final raw = _amountController.text.trim();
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
          .read(openingBalanceCentsProvider.notifier)
          .setOpeningBalance(parsedCents);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _errorText = 'Could not save opening balance: $error';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userType =
        ref.watch(activeUserProfileTypeProvider).value ??
        UserProfileType.workingProfessional;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text('Opening Wallet Balance'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            userType.openingBalanceHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _amountController,
            autofocus: true,
            enabled: !_isSaving,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Opening Balance (${AppConfig.defaultCurrencySymbol})',
              hintText: '0.00 to clear',
              prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
              errorText: _errorText,
            ),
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
