import '../../utils/app_logger.dart';

class AmountParser {
  AmountParser._();

  static final List<RegExp> _patterns = [
    // Match currency with possible commas in number (5,000 ريال)
    RegExp(
        r'(\d{1,3}(?:,\d{3})*(?:\.\d{1,2})?)\s*(?:riyal|riyals|sar|ر\.س|ريال)',
        caseSensitive: false),
    RegExp(r'(\d{1,3}(?:,\d{3})*(?:\.\d{1,2})?)\s*(?:dollar|dollars|\$|usd)',
        caseSensitive: false),
    RegExp(r'(\d{1,3}(?:,\d{3})*(?:\.\d{1,2})?)\s*(?:euro|euros|€|eur)',
        caseSensitive: false),
    RegExp(r'(\d{1,3}(?:,\d{3})*(?:\.\d{1,2})?)\s*(?:pound|pounds|£|gbp)',
        caseSensitive: false),
    RegExp(
        r'(\d{1,3}(?:,\d{3})*(?:\.\d{1,2})?)\s*(?:dirham|dirhams|aed|د\.إ|درهم)',
        caseSensitive: false),
    // Match after keywords
    RegExp(
        r'(?:spent|paid|cost|price|amount|دفعت|سعر|تكلفة|اشتريت)\s*:?\s*(\d{1,3}(?:,\d{3})*(?:\.\d{1,2})?)',
        caseSensitive: false),
    RegExp(r'(\d{1,3}(?:,\d{3})*(?:\.\d{1,2})?)\s*(?:on|for|لـ|على|بـ)',
        caseSensitive: false),
    RegExp(r'(\d{1,3}(?:,\d{3})*(?:\.\d{1,2})?)'),
  ];

  static final Map<String, double> _spokenNumbers = {
    'zero': 0,
    'one': 1,
    'two': 2,
    'three': 3,
    'four': 4,
    'five': 5,
    'six': 6,
    'seven': 7,
    'eight': 8,
    'nine': 9,
    'ten': 10,
    'eleven': 11,
    'twelve': 12,
    'thirteen': 13,
    'fourteen': 14,
    'fifteen': 15,
    'sixteen': 16,
    'seventeen': 17,
    'eighteen': 18,
    'nineteen': 19,
    'twenty': 20,
    'thirty': 30,
    'forty': 40,
    'fifty': 50,
    'sixty': 60,
    'seventy': 70,
    'eighty': 80,
    'ninety': 90,
    'hundred': 100,
    'thousand': 1000,
    'million': 1000000,
  };

  static double? parse(String text) {
    String normalized = _normalizeText(text);
    AppLogger.d('Parsing amount from: $normalized');

    for (final pattern in _patterns) {
      final match = pattern.firstMatch(normalized);
      if (match != null) {
        var amountStr = match.group(1);
        if (amountStr != null) {
          // Remove commas from the number (5,000 -> 5000)
          amountStr = amountStr.replaceAll(',', '');
          final amount = double.tryParse(amountStr);
          if (amount != null && amount > 0) {
            AppLogger.i('Amount parsed: $amount');
            return amount;
          }
        }
      }
    }

    final spokenAmount = _parseSpokenNumbers(normalized);
    if (spokenAmount != null) {
      AppLogger.i('Spoken amount parsed: $spokenAmount');
      return spokenAmount;
    }

    AppLogger.w('No amount found in text');
    return null;
  }

  static double? _parseSpokenNumbers(String text) {
    final words = text.toLowerCase().split(RegExp(r'\s+'));
    double total = 0;
    double current = 0;
    bool found = false;

    for (final word in words) {
      final cleanWord = word.replaceAll(RegExp(r'[^a-z]'), '');
      if (_spokenNumbers.containsKey(cleanWord)) {
        found = true;
        final value = _spokenNumbers[cleanWord]!;
        if (value == 100 || value == 1000 || value == 1000000) {
          current = (current == 0 ? 1 : current) * value;
        } else {
          current += value;
        }
      } else if (cleanWord == 'and') {
        continue;
      } else if (found && current > 0) {
        total += current;
        current = 0;
      }
    }

    if (current > 0) total += current;
    return found && total > 0 ? total : null;
  }

  static String _normalizeText(String text) {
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
    return result.toLowerCase();
  }
}

// import '../../utils/app_logger.dart';

// class AmountParser {
//   AmountParser._();

//   static final List<RegExp> _patterns = [
//     RegExp(r'(\d+(?:\.\d{1,2})?)\s*(?:dollar|dollars|\$|usd)',
//         caseSensitive: false),
//     RegExp(r'(\d+(?:\.\d{1,2})?)\s*(?:euro|euros|€|eur)', caseSensitive: false),
//     RegExp(r'(\d+(?:\.\d{1,2})?)\s*(?:pound|pounds|£|gbp)',
//         caseSensitive: false),
//     RegExp(r'(\d+(?:\.\d{1,2})?)\s*(?:riyal|riyals|sar|ر\.س|ريال)',
//         caseSensitive: false),
//     RegExp(r'(\d+(?:\.\d{1,2})?)\s*(?:dirham|dirhams|aed|د\.إ|درهم)',
//         caseSensitive: false),
//     RegExp(
//         r'(?:spent|paid|cost|price|amount|دفعت|سعر|تكلفة|اشتريت)\s*:?\s*(\d+(?:\.\d{1,2})?)',
//         caseSensitive: false),
//     RegExp(r'(\d+(?:\.\d{1,2})?)\s*(?:on|for|لـ|على|بـ)', caseSensitive: false),
//     RegExp(r'(\d+(?:\.\d{1,2})?)'),
//   ];

//   static final Map<String, double> _spokenNumbers = {
//     'zero': 0,
//     'one': 1,
//     'two': 2,
//     'three': 3,
//     'four': 4,
//     'five': 5,
//     'six': 6,
//     'seven': 7,
//     'eight': 8,
//     'nine': 9,
//     'ten': 10,
//     'eleven': 11,
//     'twelve': 12,
//     'thirteen': 13,
//     'fourteen': 14,
//     'fifteen': 15,
//     'sixteen': 16,
//     'seventeen': 17,
//     'eighteen': 18,
//     'nineteen': 19,
//     'twenty': 20,
//     'thirty': 30,
//     'forty': 40,
//     'fifty': 50,
//     'sixty': 60,
//     'seventy': 70,
//     'eighty': 80,
//     'ninety': 90,
//     'hundred': 100,
//     'thousand': 1000,
//     'million': 1000000,
//   };

//   static double? parse(String text) {
//     String normalized = _normalizeText(text);
//     AppLogger.d('Parsing amount from: $normalized');

//     for (final pattern in _patterns) {
//       final match = pattern.firstMatch(normalized);
//       if (match != null) {
//         final amountStr = match.group(1);
//         if (amountStr != null) {
//           final amount = double.tryParse(amountStr);
//           if (amount != null && amount > 0) {
//             AppLogger.i('Amount parsed: $amount');
//             return amount;
//           }
//         }
//       }
//     }

//     final spokenAmount = _parseSpokenNumbers(normalized);
//     if (spokenAmount != null) {
//       AppLogger.i('Spoken amount parsed: $spokenAmount');
//       return spokenAmount;
//     }

//     AppLogger.w('No amount found in text');
//     return null;
//   }

//   static double? _parseSpokenNumbers(String text) {
//     final words = text.toLowerCase().split(RegExp(r'\s+'));
//     double total = 0;
//     double current = 0;
//     bool found = false;

//     for (final word in words) {
//       final cleanWord = word.replaceAll(RegExp(r'[^a-z]'), '');
//       if (_spokenNumbers.containsKey(cleanWord)) {
//         found = true;
//         final value = _spokenNumbers[cleanWord]!;
//         if (value == 100 || value == 1000 || value == 1000000) {
//           current = (current == 0 ? 1 : current) * value;
//         } else {
//           current += value;
//         }
//       } else if (cleanWord == 'and') {
//         continue;
//       } else if (found && current > 0) {
//         total += current;
//         current = 0;
//       }
//     }

//     if (current > 0) total += current;
//     return found && total > 0 ? total : null;
//   }

//   static String _normalizeText(String text) {
//     const arabicToEnglish = {
//       '٠': '0',
//       '١': '1',
//       '٢': '2',
//       '٣': '3',
//       '٤': '4',
//       '٥': '5',
//       '٦': '6',
//       '٧': '7',
//       '٨': '8',
//       '٩': '9',
//     };
//     String result = text;
//     arabicToEnglish.forEach((arabic, english) {
//       result = result.replaceAll(arabic, english);
//     });
//     return result.toLowerCase();
//   }
// }
