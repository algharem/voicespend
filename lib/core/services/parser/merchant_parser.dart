class MerchantParser {
  MerchantParser._();

  static final List<RegExp> _patterns = [
    RegExp(
        r'(?:from|at|bought from|purchased at|paid at)\s+([A-Z][a-zA-Z0-9\s&]+?)(?:\s+(?:for|on|today|yesterday|\d|$))',
        caseSensitive: false),
    RegExp(
        r'(?:من|من محل|من متجر|من مطعم|من شركة)\s+([^\s]+(?:\s+[^\s]+){0,3})',
        caseSensitive: false),
  ];

  static String? parse(String text) {
    for (final pattern in _patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final merchant = match.group(1)?.trim();
        if (merchant != null && merchant.length > 1) {
          return merchant;
        }
      }
    }
    return null;
  }
}
