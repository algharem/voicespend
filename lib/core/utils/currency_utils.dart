import '../constants/app_constants.dart';

class CurrencyUtils {
  CurrencyUtils._();

  static String getSymbol(String currencyCode) {
    return AppConstants.currencySymbols[currencyCode.toUpperCase()] ?? '\$';
  }

  static String getName(String currencyCode) {
    return AppConstants.currencyNames[currencyCode.toUpperCase()] ??
        currencyCode;
  }

  static String formatAmount(double amount, String currencyCode,
      {bool showSymbol = true, int decimalDigits = 2}) {
    final symbol = getSymbol(currencyCode);
    final formatted = amount.toStringAsFixed(decimalDigits);
    return showSymbol ? '$symbol$formatted' : formatted;
  }

  static String formatCompact(double amount, String currencyCode) {
    final symbol = getSymbol(currencyCode);
    if (amount >= 1000000) {
      return '$symbol${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '$symbol${(amount / 1000).toStringAsFixed(1)}K';
    }
    return '$symbol${amount.toStringAsFixed(0)}';
  }

  static bool isValidCurrency(String code) {
    return AppConstants.supportedCurrencies.contains(code.toUpperCase());
  }
}
