import 'dart:math' as math;

import 'package:exp_money/core/theme/app_theme.dart';
import 'package:exp_money/core/utils/currency_formatter.dart';
import 'package:exp_money/core/widgets/category_visuals.dart';
import 'package:exp_money/features/analytics/domain/entities/financial_analytics_summary.dart';
import 'package:flutter/material.dart';

/// Interactive 12-month paired bar chart comparing Income vs. Expenses.
class IncomeVsExpenseBarChart extends StatefulWidget {
  const IncomeVsExpenseBarChart({
    required this.series,
    this.highlightedMonthKey,
    this.height = 176,
    super.key,
  });

  final List<MonthlyCashflowPoint> series;
  final String? highlightedMonthKey;
  final double height;

  @override
  State<IncomeVsExpenseBarChart> createState() =>
      _IncomeVsExpenseBarChartState();
}

class _IncomeVsExpenseBarChartState extends State<IncomeVsExpenseBarChart> {
  int? _tappedIndex;

  @override
  void didUpdateWidget(covariant IncomeVsExpenseBarChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.series != widget.series &&
        (_tappedIndex != null && _tappedIndex! >= widget.series.length)) {
      _tappedIndex = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = theme.extension<AppBrandColors>() ?? AppBrandColors.light;

    var maxCents = 0;
    for (final point in widget.series) {
      if (point.incomeCents > maxCents) maxCents = point.incomeCents;
      if (point.expenseCents > maxCents) maxCents = point.expenseCents;
    }

    final defaultIndex = widget.highlightedMonthKey == null
        ? -1
        : widget.series.indexWhere(
            (point) => point.monthKey == widget.highlightedMonthKey,
          );
    final activeIndex =
        _tappedIndex ?? (defaultIndex >= 0 ? defaultIndex : null);
    final activePoint =
        activeIndex != null && activeIndex < widget.series.length
        ? widget.series[activeIndex]
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            _LegendDot(color: brand.incomeAccent, label: 'Income'),
            const SizedBox(width: 14),
            _LegendDot(color: theme.colorScheme.primary, label: 'Expense'),
            const Spacer(),
            Text(
              maxCents > 0
                  ? 'Peak ${CurrencyFormatter.formatMinorUnits(maxCents)}'
                  : 'No activity yet',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: widget.height,
          child: maxCents <= 0
              ? Container(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      'Add income or expenses to view monthly cashflow bars',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    for (var i = 0; i < widget.series.length; i++)
                      Expanded(
                        child: _MonthBarGroup(
                          point: widget.series[i],
                          maxCents: maxCents,
                          isHighlighted:
                              widget.series[i].monthKey ==
                                  widget.highlightedMonthKey ||
                              i == activeIndex,
                          incomeColor: brand.incomeAccent,
                          expenseColor: theme.colorScheme.primary,
                          onTap: () => setState(() => _tappedIndex = i),
                        ),
                      ),
                  ],
                ),
        ),
        if (activePoint != null) ...<Widget>[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: <Widget>[
                Text(
                  activePoint.monthKey,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                Text(
                  '+${CurrencyFormatter.formatMinorUnits(activePoint.incomeCents)}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: brand.incomeAccent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '-${CurrencyFormatter.formatMinorUnits(activePoint.expenseCents)}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _MonthBarGroup extends StatelessWidget {
  const _MonthBarGroup({
    required this.point,
    required this.maxCents,
    required this.isHighlighted,
    required this.incomeColor,
    required this.expenseColor,
    required this.onTap,
  });

  final MonthlyCashflowPoint point;
  final int maxCents;
  final bool isHighlighted;
  final Color incomeColor;
  final Color expenseColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final incomeFactor = maxCents > 0
        ? (point.incomeCents / maxCents).clamp(0.0, 1.0)
        : 0.0;
    final expenseFactor = maxCents > 0
        ? (point.expenseCents / maxCents).clamp(0.0, 1.0)
        : 0.0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 1),
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 1),
        decoration: isHighlighted
            ? BoxDecoration(
                color: theme.colorScheme.primaryContainer.withValues(
                  alpha: 0.42,
                ),
                borderRadius: BorderRadius.circular(10),
              )
            : null,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final maxBarHeight = math.max(
                    8.0,
                    constraints.maxHeight - 4,
                  );
                  final incomeHeight = point.incomeCents > 0
                      ? math.max(4.0, maxBarHeight * incomeFactor)
                      : 2.0;
                  final expenseHeight = point.expenseCents > 0
                      ? math.max(4.0, maxBarHeight * expenseFactor)
                      : 2.0;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Container(
                        width: 6,
                        height: incomeHeight,
                        decoration: BoxDecoration(
                          color: point.incomeCents > 0
                              ? incomeColor
                              : theme.colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 2),
                      Container(
                        width: 6,
                        height: expenseHeight,
                        decoration: BoxDecoration(
                          color: point.expenseCents > 0
                              ? expenseColor
                              : theme.colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                point.shortLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  fontWeight: isHighlighted ? FontWeight.w800 : FontWeight.w500,
                  color: isHighlighted
                      ? theme.colorScheme.onSurface
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Proportional donut ring displaying spending distribution across categories.
class CategoryDonutChart extends StatelessWidget {
  const CategoryDonutChart({
    required this.shares,
    required this.totalExpenseCents,
    this.size = 152,
    super.key,
  });

  final List<ExpenseCategoryShare> shares;
  final int totalExpenseCents;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = theme.extension<AppBrandColors>() ?? AppBrandColors.light;
    final nonZeroShares = shares
        .where((s) => s.spentCents > 0)
        .toList(growable: false);

    final segments = nonZeroShares
        .map(
          (share) => _DonutSegment(
            color: brand.colorsForCategory(share.category).$1,
            valueCents: share.spentCents,
          ),
        )
        .toList(growable: false);

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _DonutChartPainter(
          segments: segments,
          totalCents: totalExpenseCents,
          emptyTrackColor: theme.colorScheme.surfaceContainerHighest,
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'Total Spend',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    CurrencyFormatter.formatMinorUnits(totalExpenseCents),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DonutSegment {
  const _DonutSegment({required this.color, required this.valueCents});

  final Color color;
  final int valueCents;
}

class _DonutChartPainter extends CustomPainter {
  const _DonutChartPainter({
    required this.segments,
    required this.totalCents,
    required this.emptyTrackColor,
  });

  final List<_DonutSegment> segments;
  final int totalCents;
  final Color emptyTrackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = size.width * 0.16;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = emptyTrackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    if (totalCents <= 0 || segments.isEmpty) {
      canvas.drawCircle(center, radius, trackPaint);
      return;
    }

    var startAngle = -math.pi / 2;
    final gapRadians = segments.length > 1 ? 0.035 : 0.0;
    final availableRadians = (math.pi * 2) - (gapRadians * segments.length);

    for (final segment in segments) {
      final sweep = availableRadians * (segment.valueCents / totalCents);
      final paint = Paint()
        ..color = segment.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, startAngle, math.max(0.02, sweep), false, paint);
      startAngle += sweep + gapRadians;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) {
    return oldDelegate.totalCents != totalCents ||
        oldDelegate.segments != segments ||
        oldDelegate.emptyTrackColor != emptyTrackColor;
  }
}

/// Horizontal Planned vs. Actual comparative bars per category.
class PlannedVsActualComparisonList extends StatelessWidget {
  const PlannedVsActualComparisonList({required this.entries, super.key});

  final List<PlannedVsActualEntry> entries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = theme.extension<AppBrandColors>() ?? AppBrandColors.light;

    final relevant = entries
        .where((entry) => entry.plannedCents > 0 || entry.actualCents > 0)
        .toList(growable: false);

    if (relevant.isEmpty) {
      return Text(
        'Set category budgets in the Budgets tab or log expenses to compare planned vs. actual spending.',
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }

    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            _LegendDot(
              color: theme.colorScheme.outlineVariant,
              label: 'Planned',
            ),
            const SizedBox(width: 14),
            _LegendDot(color: theme.colorScheme.primary, label: 'Actual'),
          ],
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < relevant.length; i++) ...<Widget>[
          _PlannedVsActualRow(entry: relevant[i], brand: brand),
          if (i < relevant.length - 1) const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _PlannedVsActualRow extends StatelessWidget {
  const _PlannedVsActualRow({required this.entry, required this.brand});

  final PlannedVsActualEntry entry;
  final AppBrandColors brand;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (accent, _) = brand.colorsForCategory(entry.category);
    final maxValue = math.max(entry.plannedCents, entry.actualCents);
    final plannedFraction = maxValue > 0
        ? (entry.plannedCents / maxValue).clamp(0.0, 1.0)
        : 0.0;
    final actualFraction = maxValue > 0
        ? (entry.actualCents / maxValue).clamp(0.0, 1.0)
        : 0.0;

    final isOver =
        entry.plannedCents > 0 && entry.actualCents > entry.plannedCents;
    final statusColor = entry.plannedCents == 0
        ? theme.colorScheme.onSurfaceVariant
        : isOver
        ? brand.dangerAccent
        : brand.incomeAccent;
    final varianceLabel = entry.plannedCents == 0
        ? 'No cap set'
        : isOver
        ? 'Over by ${CurrencyFormatter.formatMinorUnits(entry.actualCents - entry.plannedCents)}'
        : 'Under by ${CurrencyFormatter.formatMinorUnits(entry.varianceCents)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(
              CategoryVisuals.iconForExpenseCategory(entry.category),
              size: 16,
              color: accent,
            ),
            const SizedBox(width: 6),
            Text(
              entry.category.label,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            Text(
              varianceLabel,
              style: theme.textTheme.labelSmall?.copyWith(
                color: statusColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Actual ${CurrencyFormatter.formatMinorUnits(entry.actualCents)}'
          ' • Plan ${CurrencyFormatter.formatMinorUnits(entry.plannedCents)}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            minHeight: 6,
            value: plannedFraction,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            color: theme.colorScheme.outlineVariant,
          ),
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            minHeight: 8,
            value: actualFraction,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            color: isOver ? brand.dangerAccent : accent,
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
