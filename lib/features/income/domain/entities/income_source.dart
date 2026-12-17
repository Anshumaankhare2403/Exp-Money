import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/features/income/domain/entities/income_category.dart';

/// Immutable reusable income source definition (e.g., "Acme Corp Salary").
class IncomeSource {
  const IncomeSource({
    required this.name,
    required this.category,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.id,
    this.isSystem = false,
    this.isActive = true,
    this.syncId,
    this.userId,
    this.syncStatus = AppConfig.syncStatusPending,
    this.isDeleted = false,
  });

  final int? id;
  final String name;
  final IncomeCategory category;
  final bool isSystem;
  final bool isActive;
  final int createdAtMs;
  final int updatedAtMs;
  final String? syncId;
  final String? userId;
  final String syncStatus;
  final bool isDeleted;

  IncomeSource copyWith({
    int? id,
    String? name,
    IncomeCategory? category,
    bool? isSystem,
    bool? isActive,
    int? createdAtMs,
    int? updatedAtMs,
    String? syncId,
    String? userId,
    String? syncStatus,
    bool? isDeleted,
  }) {
    return IncomeSource(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      isSystem: isSystem ?? this.isSystem,
      isActive: isActive ?? this.isActive,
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
    return other is IncomeSource &&
        other.id == id &&
        other.name == name &&
        other.category == category &&
        other.isSystem == isSystem &&
        other.isActive == isActive &&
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
    name,
    category,
    isSystem,
    isActive,
    createdAtMs,
    updatedAtMs,
    syncId,
    userId,
    syncStatus,
    isDeleted,
  );
}
