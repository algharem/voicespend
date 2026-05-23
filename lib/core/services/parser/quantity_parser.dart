import 'package:voicespend/core/utils/app_logger.dart';

class QuantityParser {
  static const Map<String, double> arabicFractions = {
    'نصف': 0.5,
    'نص': 0.5,
    'ربع': 0.25,
    'ثلث': 0.333,
    'ثلاثة ارباع': 0.75,
  };

  static const Map<String, int> arabicNumbers = {
    'واحد': 1,
    'واحده': 1,
    'اثنين': 2,
    'إثنين': 2,
    'تلاتة': 3,
    'ثلاثة': 3,
    'اربعة': 4,
    'خمسة': 5,
    'ستة': 6,
    'سبعة': 7,
    'ثمانية': 8,
    'تسعة': 9,
    'عشرة': 10,
  };

  /// Parses Arabic quantity text like "نصف كيلو", "كيلو ونص", "500 جم"
  /// Returns the quantity value
  static double parseQuantity(String input) {
    try {
      final text = input.trim();
      AppLogger.d('[v0] QuantityParser.parseQuantity input: $text');

      // Priority 1: Try Arabic fractions FIRST (نصف, ربع, etc.)
      // This ensures "نصف كيلو" extracts 0.5, not numbers that might appear later
      for (final entry in arabicFractions.entries) {
        if (text.contains(entry.key)) {
          AppLogger.d(
              '[v0] Found Arabic fraction: ${entry.key} = ${entry.value}');

          // Check if there's a number before it (e.g., "كيلو ونصف" = 1.5)
          final beforeMatch = RegExp(r'(\d+).*${entry.key}').firstMatch(text);
          if (beforeMatch != null) {
            final baseNum = double.parse(beforeMatch.group(1)!);
            final total = baseNum + entry.value;
            AppLogger.d(
                '[v0] Found pattern "number + fraction": $baseNum + ${entry.value} = $total');
            return total;
          }

          // Check if there's a unit after it (e.g., "نصف كيلو")
          final afterMatch =
              RegExp(r'${entry.key}\s+(كيلو|جم|لتر|مل)').firstMatch(text);
          if (afterMatch != null) {
            AppLogger.d('[v0] Found pattern "fraction + unit": ${entry.value}');
            return entry.value;
          }

          AppLogger.d('[v0] Using fraction value: ${entry.value}');
          return entry.value;
        }
      }

      // Priority 2: Try to extract English number (but not in currency context like "5,000 ريال")
      // Check if the number is NOT followed by a comma and currency
      final englishNumberMatch =
          RegExp(r'(\d+(?:\.\d+)?)(?![\s,]*(?:ريال|دولار|SR|YER))')
              .firstMatch(text);
      if (englishNumberMatch != null) {
        // Make sure this number is in a quantity context (followed by unit)
        final afterNumberMatch =
            RegExp(r'(\d+(?:\.\d+)?)\s+(جم|جرام|كيلو|لتر|مل|كوب|باكت)')
                .firstMatch(text);
        if (afterNumberMatch != null) {
          final number = double.parse(afterNumberMatch.group(1)!);
          AppLogger.d('[v0] Extracted English number with unit: $number');
          return number;
        }
      }

      // Priority 3: Try Arabic written numbers
      for (final entry in arabicNumbers.entries) {
        if (text.contains(entry.key)) {
          AppLogger.d(
              '[v0] Found Arabic number: ${entry.key} = ${entry.value}');
          return entry.value.toDouble();
        }
      }

      // Default to 1 if no quantity found
      AppLogger.d('[v0] No quantity found, defaulting to 1.0');
      return 1.0;
    } catch (e) {
      AppLogger.e(
          '[v0] Failed to parse quantity: $input', e, StackTrace.current);
      return 1.0;
    }
  }

  /// Extracts quantity and returns the numeric value
  /// Handles formats like "500", "0.5", "نصف", "ربع"
  static Map<String, dynamic> extractQuantityInfo(String input) {
    final quantity = parseQuantity(input);
    return {
      'quantity': quantity,
      'originalText': input,
    };
  }
}

// import 'package:voicespend/core/utils/app_logger.dart';

// class QuantityParser {
//   static const Map<String, double> arabicFractions = {
//     'نصف': 0.5,
//     'نص': 0.5,
//     'ربع': 0.25,
//     'ثلث': 0.333,
//     'ثلاثة ارباع': 0.75,
//   };

//   static const Map<String, int> arabicNumbers = {
//     'واحد': 1,
//     'واحده': 1,
//     'اثنين': 2,
//     'إثنين': 2,
//     'تلاتة': 3,
//     'ثلاثة': 3,
//     'اربعة': 4,
//     'خمسة': 5,
//     'ستة': 6,
//     'سبعة': 7,
//     'ثمانية': 8,
//     'تسعة': 9,
//     'عشرة': 10,
//   };

//   /// Parses Arabic quantity text like "نصف كيلو", "كيلو ونص", "500 جم"
//   /// Returns the quantity value
//   static double parseQuantity(String input) {
//     try {
//       final text = input.trim();
//       AppLogger.d('[v0] QuantityParser.parseQuantity input: $text');

//       // Try to extract English number first
//       final englishNumberMatch = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(text);
//       if (englishNumberMatch != null) {
//         final number = double.parse(englishNumberMatch.group(1)!);
//         AppLogger.d('[v0] Extracted English number: $number');
//         return number;
//       }

//       // Try Arabic fractions (نصف, ربع, etc.)
//       for (final entry in arabicFractions.entries) {
//         if (text.contains(entry.key)) {
//           AppLogger.d(
//               '[v0] Found Arabic fraction: ${entry.key} = ${entry.value}');

//           // Check if there's a number before it (e.g., "كيلو ونصف" = 1.5)
//           final beforeMatch = RegExp(r'(\d+).*${entry.key}').firstMatch(text);
//           if (beforeMatch != null) {
//             final baseNum = double.parse(beforeMatch.group(1)!);
//             final total = baseNum + entry.value;
//             AppLogger.d(
//                 '[v0] Found pattern "number + fraction": $baseNum + ${entry.value} = $total');
//             return total;
//           }

//           // Check if there's a unit after it (e.g., "نصف كيلو")
//           final afterMatch =
//               RegExp(r'${entry.key}\s+(كيلو|جم|لتر|مل)').firstMatch(text);
//           if (afterMatch != null) {
//             AppLogger.d('[v0] Found pattern "fraction + unit": ${entry.value}');
//             return entry.value;
//           }

//           AppLogger.d('[v0] Using fraction value: ${entry.value}');
//           return entry.value;
//         }
//       }

//       // Try Arabic written numbers
//       for (final entry in arabicNumbers.entries) {
//         if (text.contains(entry.key)) {
//           AppLogger.d(
//               '[v0] Found Arabic number: ${entry.key} = ${entry.value}');
//           return entry.value.toDouble();
//         }
//       }

//       // Default to 1 if no quantity found
//       AppLogger.d('[v0] No quantity found, defaulting to 1.0');
//       return 1.0;
//     } catch (e) {
//       AppLogger.e(
//           '[v0] Failed to parse quantity: $input', e, StackTrace.current);
//       return 1.0;
//     }
//   }

//   /// Extracts quantity and returns the numeric value
//   /// Handles formats like "500", "0.5", "نصف", "ربع"
//   static Map<String, dynamic> extractQuantityInfo(String input) {
//     final quantity = parseQuantity(input);
//     return {
//       'quantity': quantity,
//       'originalText': input,
//     };
//   }
// }

// // import 'package:voicespend/core/utils/app_logger.dart';

// // // import '../../core/utils/app_logger.dart';

// // class QuantityParser {
// //   static const Map<String, double> arabicFractions = {
// //     'نصف': 0.5,
// //     'نص': 0.5,
// //     'ربع': 0.25,
// //     'ثلث': 0.333,
// //     'ثلاثة ارباع': 0.75,
// //   };

// //   static const Map<String, int> arabicNumbers = {
// //     'واحد': 1,
// //     'واحده': 1,
// //     'اثنين': 2,
// //     'إثنين': 2,
// //     'تلاتة': 3,
// //     'ثلاثة': 3,
// //     'اربعة': 4,
// //     'خمسة': 5,
// //     'ستة': 6,
// //     'سبعة': 7,
// //     'ثمانية': 8,
// //     'تسعة': 9,
// //     'عشرة': 10,
// //   };

// //   /// Parses Arabic quantity text like "نصف كيلو", "كيلو ونص", "500 جم"
// //   /// Returns the quantity value
// //   static double parseQuantity(String input) {
// //     try {
// //       final text = input.trim().toLowerCase();

// //       // Try to extract English number first
// //       final englishNumberMatch = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(text);
// //       if (englishNumberMatch != null) {
// //         final number = double.parse(englishNumberMatch.group(1)!);
// //         return number;
// //       }

// //       // Try Arabic fractions (نصف, ربع, etc.)
// //       for (final entry in arabicFractions.entries) {
// //         if (text.contains(entry.key)) {
// //           // Check if there's a number before it (e.g., "كيلو ونصف" = 1.5)
// //           final beforeMatch = RegExp(r'(\d+).*${entry.key}').firstMatch(text);
// //           if (beforeMatch != null) {
// //             final baseNum = double.parse(beforeMatch.group(1)!);
// //             return baseNum + entry.value;
// //           }
// //           return entry.value;
// //         }
// //       }

// //       // Try Arabic written numbers
// //       for (final entry in arabicNumbers.entries) {
// //         if (text.contains(entry.key)) {
// //           return entry.value.toDouble();
// //         }
// //       }

// //       // Default to 1 if no quantity found
// //       return 1.0;
// //     } catch (e) {
// //       AppLogger.e('Failed to parse quantity: $input', e, StackTrace.current);
// //       return 1.0;
// //     }
// //   }

// //   /// Extracts quantity and returns the numeric value
// //   /// Handles formats like "500", "0.5", "نصف", "ربع"
// //   static Map<String, dynamic> extractQuantityInfo(String input) {
// //     final quantity = parseQuantity(input);
// //     return {
// //       'quantity': quantity,
// //       'originalText': input,
// //     };
// //   }
// // }
