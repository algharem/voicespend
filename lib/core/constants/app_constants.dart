class AppConstants {
  AppConstants._();

  static const String appName = 'VoiceSpend';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Finance tracking as natural as speaking';

  // Feature Flags
  static const bool enableAiInsights = false;
  static const bool enableCloudSync = false;
  static const bool enableOcrScanning = false;
  static const bool enablePremiumFeatures = false;

  // Timing
  static const Duration voiceListenTimeout = Duration(seconds: 30);
  static const Duration voicePauseTimeout = Duration(seconds: 3);
  static const Duration debounceDuration = Duration(milliseconds: 300);
  static const Duration animationDuration = Duration(milliseconds: 300);

  // Limits
  static const int maxRecentExpenses = 50;
  static const int maxSearchResults = 100;
  static const double duplicateThresholdMinutes = 1.0;

  // Currencies
  static const List<String> supportedCurrencies = [
    'USD',
    'EUR',
    'GBP',
    'SAR',
    'AED',
    'EGP',
    'QAR',
    'KWD',
    'YER'
  ];

  static const Map<String, String> currencySymbols = {
    'USD': '\$',
    'EUR': '€',
    'GBP': '£',
    'SAR': 'ر.س',
    'AED': 'د.إ',
    'EGP': 'ج.م',
    'QAR': 'ر.ق',
    'KWD': 'د.ك',
    'YER': 'ر.ي',
  };

  static const Map<String, String> currencyNames = {
    'USD': 'US Dollar',
    'EUR': 'Euro',
    'GBP': 'British Pound',
    'SAR': 'Saudi Riyal',
    'AED': 'UAE Dirham',
    'EGP': 'Egyptian Pound',
    'QAR': 'Qatari Riyal',
    'KWD': 'Kuwaiti Dinar',
    'YER': 'Yemeni Rial',
  };
}

enum TransactionType {
  expense,
  income,
  transfer,
  adjustment,
}

enum FamilyRole {
  father,
  mother,
  child,
  guest,
}

enum AppThemeMode {
  system,
  light,
  dark,
  amoled,
}

enum VoiceProcessingState {
  idle,
  requestingPermission,
  ready,
  listening,
  processing,
  parsed,
  saving,
  success,
  failed,
}
