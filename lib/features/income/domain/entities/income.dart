import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/features/income/domain/entities/income_category.dart';

/// Immutable domain entity representing a single recorded income entry.
class Income {
  const Income({
    required this.monthKey,
    required this.category,
    required this.sourceName,
    required this.title,
    required this.amountCents,
    required this.incomeDate,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.id,
    this.sourceId,
    this.note,
    this.syncId,
    this.userId,
    this.syncStatus = AppConfig.syncStatusPending,
    this.isDeleted = false,
  });

  final int? id;
  final String monthKey;
  final IncomeCategory category;
  final int? sourceId;
  final String sourceName;
  final String title;
  final int amountCents;
  final String incomeDate;
  final String? note;
  final int createdAtMs;
  final int updatedAtMs;
  final String? syncId;
  final String? userId;
  final String syncStatus;
  final bool isDeleted;

  Income copyWith({
    int? id,
    String? monthKey,
    IncomeCategory? category,
    int? sourceId,
    bool clearSourceId = false,
    String? sourceName,
    String? title,
    int? amountCents,
    String? incomeDate,
    String? note,
    bool clearNote = false,
    int? createdAtMs,
    int? updatedAtMs,
    String? syncId,
    String? userId,
    String? syncStatus,
    bool? isDeleted,
  }) {
    return Income(
      id: id ?? this.id,
      monthKey: monthKey ?? this.monthKey,
      category: category ?? this.category,
      sourceId: clearSourceId ? null : (sourceId ?? this.sourceId),
      sourceName: sourceName ?? this.sourceName,
      title: title ?? this.title,
      amountCents: amountCents ?? this.amountCents,
      incomeDate: incomeDate ?? this.incomeDate,
      note: clearNote ? null : (note ?? this.note),
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      syncId: syncId ?? this.syncId,
      userId: userId ?? this.userId,
      syncStatus: syncStatus ?? this.syncStatus,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Income &&
        other.id == id &&
        other.monthKey == monthKey &&
        other.category == category &&
        other.sourceId == sourceId &&
        other.sourceName == sourceName &&
        other.title == title &&
        other.amountCents == amountCents &&
        other.incomeDate == incomeDate &&
        other.note == note &&
        other.createdAtMs == createdAtMs &&
        other.updatedAtMs == updatedAtMs &&
        other.syncId == syncId &&
        other.userId == userId &&
        other.syncStatus == syncStatus &&
        other.isDeleted == isDeleted;
  }

  @override
  int get hashCode => Object.hash(
    id,
    monthKey,
    category,
    sourceId,
    sourceName,
    title,
    amountCents,
    incomeDate,
    note,
    createdAtMs,
    updatedAtMs,
    syncId,
    userId,
    syncStatus,
    isDeleted,
  );
}
