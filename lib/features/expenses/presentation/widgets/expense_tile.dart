import 'package:exp_money/core/utils/currency_formatter.dart';
import 'package:exp_money/features/expenses/domain/entities/expense.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';
import 'package:flutter/material.dart';

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({
    required this.expense,
    required this.onTap,
    required this.onDelete,
    super.key,
  });

  final Expense expense;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconData = switch (expense.category) {
      ExpenseCategory.fixed => Icons.home_work_outlined,
      ExpenseCategory.fun => Icons.celebration_outlined,
      ExpenseCategory.unexpected => Icons.bolt_outlined,
    };

    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        child: Icon(iconData),
      ),
      title: Text(
        expense.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${expense.category.label} • ${expense.expenseDate}'
        '${expense.note != null ? ' • ${expense.note}' : ''}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            CurrencyFormatter.formatMinorUnits(expense.amountCents),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete expense',
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
