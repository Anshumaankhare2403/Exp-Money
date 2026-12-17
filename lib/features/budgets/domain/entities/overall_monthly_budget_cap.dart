import 'package:exp_money/core/config/app_config.dart';

/// Immutable explicit overall monthly spending cap (cross-category total).
class OverallMonthlyBudgetCap {
  const OverallMonthlyBudgetCap({
    required this.monthKey,
    required this.capCents,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.warningThresholdBps = AppConfig.defaultWarningThresholdBps,
    this.userId,
  });

  final String monthKey;
  final int capCents;
  final int warningThresholdBps;
  final int createdAtMs;
  final int updatedAtMs;
  final String? userId;
}
