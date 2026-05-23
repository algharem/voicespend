// TODO Implement this library.import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/category_constants.dart';
import '../constants/app_constants.dart';

final nlpParserProvider =
    Provider<NLPParserService>((ref) => NLPParserService());

class ParsedExpense {
  final double? amount;
  final String? currency;
  final String? category;
  final String? description;
  final DateTime? date;
  final String? merchant;
  final String? rawText;

  ParsedExpense({
    this.amount,
    this.currency,
    this.category,
    this.description,
    this.date,
    this.merchant,
    this.rawText,
  });

  ParsedExpense copyWith({
    double? amount,
    String? currency,
    String? category,
    String? description,
    DateTime? date,
    String? merchant,
    String? rawText,
  }) {
    return ParsedExpense(
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      category: category ?? this.category,
      description: description ?? this.description,
      date: date ?? this.date,
      merchant: merchant ?? this.merchant,
      rawText: rawText ?? this.rawText,
    );
  }

  bool get isComplete => amount != null && category != null;

  Map<String, dynamic> toJson() => {
        'amount': amount,
        'currency': currency,
        'category': category,
        'description': description,
        'date': date?.toIso8601String(),
        'merchant': merchant,
        'rawText': rawText,
      };
}

class NLPParserService {
  // Amount patterns
  final List<RegExp> _amountPatterns = [
    RegExp(r'(\d+(?:\.\d{1,2})?)\s*(?:dollar|dollars|\$|usd)',
        caseSensitive: false),
    RegExp(r'(\d+(?:\.\d{1,2})?)\s*(?:euro|euros|€|eur)', caseSensitive: false),
    RegExp(r'(\d+(?:\.\d{1,2})?)\s*(?:pound|pounds|£|gbp)',
        caseSensitive: false),
    RegExp(r'(\d+(?:\.\d{1,2})?)\s*(?:riyal|riyals|sar|ر\.س)',
        caseSensitive: false),
    RegExp(r'(\d+(?:\.\d{1,2})?)\s*(?:dirham|dirhams|aed|د\.إ)',
        caseSensitive: false),
    RegExp(r'(\d+(?:\.\d{1,2})?)\s*(?:pound|pounds|egp|ج\.م)',
        caseSensitive: false),
    RegExp(
        r'(?:spent|paid|cost|price|amount|دفعت|سعر|تكلفة)\s*:?\s*(\d+(?:\.\d{1,2})?)',
        caseSensitive: false),
    RegExp(r'(\d+(?:\.\d{1,2})?)\s*(?:on|for|لـ|على)', caseSensitive: false),
    RegExp(r'(\d+(?:\.\d{1,2})?)'),
  ];

  // Currency keywords
  final Map<String, String> _currencyMap = {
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
    'dirham': 'AED',
    'dirhams': 'AED',
    'aed': 'AED',
    'د.إ': 'AED',
    'درهم': 'AED',
    'egp': 'EGP',
    'ج.م': 'EGP',
    'جنيه': 'EGP',
  };

  // Date patterns
  final Map<String, int> _relativeDays = {
    'today': 0,
    'yesterday': -1,
    'tomorrow': 1,
    'النهاردة': 0,
    'النهارده': 0,
    'اليوم': 0,
    'امبارح': -1,
    'أمس': -1,
    'بكرة': 1,
    'غدا': 1,
    'غداً': 1,
  };

  final Map<String, int> _weekDays = {
    'monday': DateTime.monday,
    'tuesday': DateTime.tuesday,
    'wednesday': DateTime.wednesday,
    'thursday': DateTime.thursday,
    'friday': DateTime.friday,
    'saturday': DateTime.saturday,
    'sunday': DateTime.sunday,
  };

  ParsedExpense parse(String text) {
    text = text.toLowerCase().trim();

    final amount = _extractAmount(text);
    final currency = _extractCurrency(text) ?? 'YER';
    final category = _extractCategory(text);
    final description = _extractDescription(text, category);
    final date = _extractDate(text);
    final merchant = _extractMerchant(text);

    return ParsedExpense(
      amount: amount,
      currency: currency,
      category: category,
      description: description,
      date: date,
      merchant: merchant,
      rawText: text,
    );
  }

  double? _extractAmount(String text) {
    // Handle Arabic numerals
    String normalizedText = _normalizeArabicNumbers(text);

    for (final pattern in _amountPatterns) {
      final match = pattern.firstMatch(normalizedText);
      if (match != null) {
        final amountStr = match.group(1);
        if (amountStr != null) {
          return double.tryParse(amountStr);
        }
      }
    }
    return null;
  }

  String? _extractCurrency(String text) {
    for (final entry in _currencyMap.entries) {
      if (text.contains(entry.key.toLowerCase())) {
        return entry.value;
      }
    }
    // Default based on keywords or context
    if (text.contains('ريال') || text.contains('ريالات')) return 'SAR';
    if (text.contains('درهم') || text.contains('دراهم')) return 'AED';
    return null;
  }

  String? _extractCategory(String text) {
    for (final entry in CategoryConstants.defaultCategories.entries) {
      final keywords = entry.value['keywords'] as List<String>;
      for (final keyword in keywords) {
        if (text.contains(keyword.toLowerCase())) {
          return entry.value['name'] as String;
        }
      }
    }
    return null;
  }

  String? _extractDescription(String text, String? detectedCategory) {
    // Remove amount, currency words, and category keywords to get description
    String cleaned = text;

    // Remove amounts
    cleaned = cleaned.replaceAll(RegExp(r'\d+(?:\.\d{1,2})?'), '');

    // Remove common words
    final wordsToRemove = [
      'spent',
      'paid',
      'bought',
      'for',
      'on',
      'today',
      'yesterday',
      'tomorrow',
      'dollars',
      'dollar',
      'usd',
      'amount',
      'cost',
      'price',
      'دفعت',
      'اشتريت',
      'سعر',
      'تكلفة',
      'اليوم',
      'امبارح',
      'بكرة',
    ];

    for (final word in wordsToRemove) {
      cleaned = cleaned.replaceAll(RegExp(word, caseSensitive: false), '');
    }

    // Remove currency symbols
    cleaned = cleaned.replaceAll(RegExp(r'[\$\€\£]'), '');

    cleaned = cleaned.trim();
    cleaned = cleaned.replaceAll(RegExp(r'\s+'), ' ');

    return cleaned.isNotEmpty ? cleaned : detectedCategory?.toLowerCase();
  }

  DateTime? _extractDate(String text) {
    final now = DateTime.now();

    // Check relative dates
    for (final entry in _relativeDays.entries) {
      if (text.contains(entry.key.toLowerCase())) {
        return now.add(Duration(days: entry.value));
      }
    }

    // Check for "last week", "last month"
    if (text.contains('last week') || text.contains('الأسبوع الماضي')) {
      return now.subtract(const Duration(days: 7));
    }
    if (text.contains('last month') || text.contains('الشهر الماضي')) {
      return DateTime(now.year, now.month - 1, now.day);
    }

    // Check for day names
    for (final entry in _weekDays.entries) {
      if (text.contains(entry.key.toLowerCase())) {
        final targetWeekday = entry.value;
        final currentWeekday = now.weekday;
        int daysDifference = targetWeekday - currentWeekday;
        if (daysDifference > 0) daysDifference -= 7; // Last occurrence
        return now.add(Duration(days: daysDifference));
      }
    }

    return now; // Default to today
  }

  String? _extractMerchant(String text) {
    // Look for "at [merchant]" or "from [merchant]"
    final patterns = [
      RegExp(
          r'(?:at|from|from store|at store)\s+([a-zA-Z\s]+?)(?:\s+(?:for|on|today|yesterday|\d|$))',
          caseSensitive: false),
      RegExp(r'(?:من|من محل|من متجر)\s+([^\s]+(?:\s+[^\s]+){0,3})',
          caseSensitive: false),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        return match.group(1)?.trim();
      }
    }
    return null;
  }

  String _normalizeArabicNumbers(String text) {
    const arabicToEnglish = {
      '٠': '0',
      '١': '1',
      '٢': '2',
      '٣': '3',
      '٤': '4',
      '٥': '5',
      '٦': '6',
      '٧': '7',
      '٨': '8',
      '٩': '9',
    };

    String result = text;
    arabicToEnglish.forEach((arabic, english) {
      result = result.replaceAll(arabic, english);
    });
    return result;
  }
}
