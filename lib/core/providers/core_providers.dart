import 'package:exp_money/core/database/app_database.dart';
import 'package:exp_money/core/utils/month_key_utils.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'core_providers.g.dart';

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) => AppDatabase.instance;

@Riverpod(keepAlive: true)
class SelectedMonthKey extends _$SelectedMonthKey {
  @override
  String build() => MonthKeyUtils.fromDateTime(DateTime.now());

  void selectMonth(String monthKey) {
    if (!MonthKeyUtils.isValidMonthKey(monthKey)) {
      throw ArgumentError.value(monthKey, 'monthKey', 'Invalid YYYY-MM key');
    }
    state = monthKey;
  }

  void previousMonth() {
    state = MonthKeyUtils.shiftMonth(state, -1);
  }

  void nextMonth() {
    state = MonthKeyUtils.shiftMonth(state, 1);
  }
}
