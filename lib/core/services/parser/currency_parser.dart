class CurrencyParser {
  CurrencyParser._();

  static final Map<String, String> _currencyKeywords = {
    'dollar': 'USD',
    'dollars': 'USD',
    '\$': 'USD',
    'usd': 'USD',
    'euro': 'EUR',
    'euros': 'EUR',
    '€': 'EUR',
    'eur': 'EUR',
    'pound': 'GBP',
    'pounds': 'GBP',
    '£': 'GBP',
    'gbp': 'GBP',
    'riyal': 'SAR',
    'riyals': 'SAR',
    'sar': 'SAR',
    'ر.س': 'SAR',
    'ر.ي': 'YER',
    'ريال': 'SAR',
    'ريالات': 'SAR',
    'dirham': 'AED',
    'dirhams': 'AED',
    'aed': 'AED',
    'د.إ': 'AED',
    'درهم': 'AED',
    'دراهم': 'AED',
    'egp': 'EGP',
    'ج.م': 'EGP',
    'جنيه': 'EGP',
    'جنيهات': 'EGP',
    'yer': 'YER',
    'yemeni rial': 'YER',
    'ريال يمني': 'YER',
  };

  static String? parse(String text) {
    final lowerText = text.toLowerCase();

    for (final entry in _currencyKeywords.entries) {
      if (lowerText.contains(entry.key.toLowerCase())) {
        return entry.value;
      }
    }

    if (lowerText.contains('ريال') && !lowerText.contains('ريال سعودي')) {
      return 'YER';
    }

    return null;
  }

  static String detectFromLocale(String locale) {
    switch (locale.toLowerCase()) {
      case 'ar_sa':
        return 'YER';
      case 'ar_ae':
        return 'AED';
      case 'ar_eg':
        return 'EGP';
      case 'ar_ye':
        return 'YER';
      case 'ar-sa':
        return 'YER';
      case 'en_gb':
        return 'GBP';
      case 'en_eu':
        return 'EUR';
      default:
        return 'YER';
    }
  }
}
