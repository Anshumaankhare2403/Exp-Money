import 'package:exp_money/core/config/app_config.dart';
import 'package:intl/intl.dart';

/// Converts minor-unit integers (`cents`) into localized display strings.
abstract final class CurrencyFormatter {
  static final NumberFormat _defaultFormatter = NumberFormat.currency(
    locale: AppConfig.defaultLocale,
    symbol: AppConfig.defaultCurrencySymbol,
    decimalDigits: AppConfig.currencyDecimalDigits,
  );

  /// Formats minor units (`1250` -> `₹12.50`, `-500` -> `-₹5.00`).
  static String formatMinorUnits(int amountCents) {
    final majorValue = amountCents / AppConfig.minorUnitsPerMajor;
    return _defaultFormatter.format(majorValue);
  }

  /// Parses major-unit user input (e.g., `"12.50"` or `"1,250"`) into minor units.
  ///
  /// Returns `null` if invalid or non-finite.
  static int? parseMajorToMinorUnits(String rawInput) {
    final normalized = rawInput.trim().replaceAll(',', '');
    if (normalized.isEmpty) {
      return null;
    }

    final match = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(normalized);
    if (match == null) {
      return null;
    }

    final majorPart = int.tryParse(match.group(1)!);
    if (majorPart == null) {
      return null;
    }

    final rawFraction = match.group(2) ?? '';
    final paddedFraction = rawFraction.padRight(
      AppConfig.currencyDecimalDigits,
      '0',
    );
    final minorPart = int.tryParse(paddedFraction) ?? 0;
    final total = majorPart * AppConfig.minorUnitsPerMajor + minorPart;
    if (total > AppConfig.maxAmountCents) {
      return null;
    }
    return total;
  }

  /// Formats minor units into plain decimal text for text inputs (`1250` -> `12.50`).
  static String formatInputMajor(int amountCents) {
    final majorValue = amountCents / AppConfig.minorUnitsPerMajor;
    return majorValue.toStringAsFixed(AppConfig.currencyDecimalDigits);
  }
}
