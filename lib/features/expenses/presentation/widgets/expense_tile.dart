import 'package:exp_money/core/theme/app_theme.dart';
import 'package:exp_money/core/utils/currency_formatter.dart';
import 'package:exp_money/core/widgets/category_visuals.dart';
import 'package:exp_money/features/expenses/domain/entities/expense.dart';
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
    final brand = context.brandColors;
    final (Color catAccent, Color catContainer) = brand.colorsForCategory(
      expense.category,
    );

    final iconData = CategoryVisuals.iconForExpenseCategory(expense.category);
    final hasReceipt =
        expense.receiptPath != null && expense.receiptPath!.isNotEmpty;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: <Widget>[
              CircleAvatar(
                radius: 21,
                backgroundColor: catContainer,
                child: Icon(iconData, color: catAccent, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            expense.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (hasReceipt) ...<Widget>[
                          const SizedBox(width: 6),
                          Icon(
                            Icons.receipt_long_rounded,
                            size: 15,
                            color: theme.colorScheme.primary,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${expense.category.label} • ${expense.expenseDate}'
                      '${expense.note != null ? ' • ${expense.note}' : ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                CurrencyFormatter.formatMinorUnits(expense.amountCents),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                tooltip: 'Delete expense',
                onPressed: onDelete,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
