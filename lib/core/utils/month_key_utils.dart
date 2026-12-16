import 'package:intl/intl.dart';

/// Timezone-immune helpers for canonical `YYYY-MM` and `YYYY-MM-DD` strings.
abstract final class MonthKeyUtils {
  static final RegExp _monthKeyRegex = RegExp(r'^\d{4}-(0[1-9]|1[0-2])$');
  static final RegExp _expenseDateRegex = RegExp(
    r'^\d{4}-(0[1-9]|1[0-2])-(0[1-9]|[12]\d|3[01])$',
  );
  static final DateFormat _monthLabelFormat = DateFormat('MMMM yyyy');

  static String fromDateTime(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$year-$month';
  }

  static String formatExpenseDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static String monthKeyFromExpenseDate(String expenseDate) {
    if (!isValidExpenseDate(expenseDate)) {
      throw ArgumentError.value(
        expenseDate,
        'expenseDate',
        'Expected YYYY-MM-DD format',
      );
    }
    return expenseDate.substring(0, 7);
  }

  static bool isValidMonthKey(String value) => _monthKeyRegex.hasMatch(value);

  static bool isValidExpenseDate(String value) =>
      _expenseDateRegex.hasMatch(value);

  static String shiftMonth(String monthKey, int deltaMonths) {
    final parsed = parseMonthKey(monthKey);
    final shifted = DateTime(parsed.year, parsed.month + deltaMonths);
    return fromDateTime(shifted);
  }

  static DateTime parseMonthKey(String monthKey) {
    if (!isValidMonthKey(monthKey)) {
      throw ArgumentError.value(
        monthKey,
        'monthKey',
        'Expected YYYY-MM format',
      );
    }
    final parts = monthKey.split('-');
    return DateTime(int.parse(parts[0]), int.parse(parts[1]));
  }

  static DateTime parseExpenseDate(String expenseDate) {
    if (!isValidExpenseDate(expenseDate)) {
      throw ArgumentError.value(
        expenseDate,
        'expenseDate',
        'Expected YYYY-MM-DD format',
      );
    }
    final parts = expenseDate.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  static String formatReadableMonth(String monthKey) {
    return _monthLabelFormat.format(parseMonthKey(monthKey));
  }
}
