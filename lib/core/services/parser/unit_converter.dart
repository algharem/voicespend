import 'package:voicespend/core/utils/app_logger.dart';

class UnitConverter {
  static const Map<String, double> unitToGrams = {
    // Weight units
    'جم': 1.0,
    'جرام': 1.0,
    'غرام': 1.0,
    'كيلو': 1000.0,
    'كج': 1000.0,
    'رطل': 453.592,
    'أونصة': 28.3495,
    'ز': 1.0,
    'كغ': 1000.0,
    // Volume units (milk, oil, etc - converted to ml)
    'مل': 1.0,
    'ملي': 1.0,
    'لتر': 1000.0,
    'ل': 1000.0,
    'كوب': 240.0,
    'ملعقة': 5.0,
  };

  static const Map<String, String> unitCategories = {
    'جم': 'weight',
    'جرام': 'weight',
    'كيلو': 'weight',
    'كج': 'weight',
    'كغ': 'weight',
    'مل': 'volume',
    'لتر': 'volume',
    'كوب': 'volume',
  };

  /// Converts any unit to base unit (grams for weight, ml for volume)
  /// Returns conversion factor
  static double getConversionFactor(String unit) {
    try {
      final normalized = unit.trim().toLowerCase();
      return unitToGrams[normalized] ?? 1.0;
    } catch (e) {
      AppLogger.e('Failed to get conversion factor for unit: $unit', e,
          StackTrace.current);
      return 1.0;
    }
  }

  /// Parses unit from text like "500 جم", "كيلو", "لتر"
  /// Prioritizes longer units to avoid "ز" matching before "لتر"
  static String? extractUnit(String input) {
    try {
      final text = input.toLowerCase().trim();

      // Look for known units - prioritize longer units first (لتر before ل, كيلو before ز)
      final sortedUnits = unitToGrams.keys.toList()
        ..sort((a, b) =>
            b.length.compareTo(a.length)); // Sort by length descending

      for (final unit in sortedUnits) {
        // Use word boundary to avoid partial matches (لتر won't match "زيت")
        // Look for the unit as a standalone word or after a number
        if (RegExp(r'(?:^|[\s\d])' + RegExp.escape(unit) + r'(?:\s|$)')
            .hasMatch(text)) {
          return unit;
        }
      }
      return null;
    } catch (e) {
      AppLogger.e('Failed to extract unit from: $input', e, StackTrace.current);
      return null;
    }
  }

  /// Normalizes quantity to base unit (كيلو for weight, لتر for volume)
  /// Returns normalized value and base unit
  static Map<String, dynamic> normalizeQuantity(double quantity, String? unit) {
    try {
      if (unit == null || unit.isEmpty) {
        return {
          'normalizedQuantity': quantity,
          'baseUnit': 'كيلو',
          'category': 'weight',
        };
      }

      final normalizedUnit = unit.toLowerCase().trim();
      final category = unitCategories[normalizedUnit] ?? 'weight';

      if (category == 'weight') {
        // Convert everything to kilograms
        if (['جم', 'جرام', 'غرام'].contains(normalizedUnit)) {
          return {
            'normalizedQuantity': quantity / 1000.0,
            'baseUnit': 'كيلو',
            'category': 'weight',
          };
        } else if (['كيلو', 'كج', 'كغ'].contains(normalizedUnit)) {
          return {
            'normalizedQuantity': quantity,
            'baseUnit': 'كيلو',
            'category': 'weight',
          };
        } else {
          // Other weight units (رطل, أونصة, etc.)
          final factor = getConversionFactor(normalizedUnit);
          return {
            'normalizedQuantity': (quantity * factor) / 1000.0,
            'baseUnit': 'كيلو',
            'category': 'weight',
          };
        }
      } else {
        // Convert everything to liters (volume)
        if (['مل', 'ملي'].contains(normalizedUnit)) {
          return {
            'normalizedQuantity': quantity / 1000.0,
            'baseUnit': 'لتر',
            'category': 'volume',
          };
        } else if (['لتر', 'ل'].contains(normalizedUnit)) {
          return {
            'normalizedQuantity': quantity,
            'baseUnit': 'لتر',
            'category': 'volume',
          };
        } else {
          // Other volume units (كوب, ملعقة, etc.)
          final factor = getConversionFactor(normalizedUnit);
          return {
            'normalizedQuantity': (quantity * factor) / 1000.0,
            'baseUnit': 'لتر',
            'category': 'volume',
          };
        }
      }
    } catch (e) {
      AppLogger.e('[v0] Failed to normalize quantity', e, StackTrace.current);
      return {
        'normalizedQuantity': quantity,
        'baseUnit': 'كيلو',
        'category': 'weight',
      };
    }
  }
}

// import 'package:voicespend/core/utils/app_logger.dart';

// class UnitConverter {
//   static const Map<String, double> unitToGrams = {
//     // Weight units
//     'جم': 1.0,
//     'جرام': 1.0,
//     'غرام': 1.0,
//     'كيلو': 1000.0,
//     'كج': 1000.0,
//     'رطل': 453.592,
//     'أونصة': 28.3495,
//     'ز': 1.0,
//     'كغ': 1000.0,
//     // Volume units (milk, oil, etc - converted to ml)
//     'مل': 1.0,
//     'ملي': 1.0,
//     'لتر': 1000.0,
//     'ل': 1000.0,
//     'كوب': 240.0,
//     'ملعقة': 5.0,
//   };

//   static const Map<String, String> unitCategories = {
//     'جم': 'weight',
//     'جرام': 'weight',
//     'كيلو': 'weight',
//     'كج': 'weight',
//     'كغ': 'weight',
//     'مل': 'volume',
//     'لتر': 'volume',
//     'كوب': 'volume',
//   };

//   /// Converts any unit to base unit (grams for weight, ml for volume)
//   /// Returns conversion factor
//   static double getConversionFactor(String unit) {
//     try {
//       final normalized = unit.trim().toLowerCase();
//       return unitToGrams[normalized] ?? 1.0;
//     } catch (e) {
//       AppLogger.e('Failed to get conversion factor for unit: $unit', e,
//           StackTrace.current);
//       return 1.0;
//     }
//   }

//   /// Parses unit from text like "500 جم", "كيلو", "لتر"
//   static String? extractUnit(String input) {
//     try {
//       final text = input.toLowerCase().trim();

//       // Look for known units
//       for (final unit in unitToGrams.keys) {
//         if (text.contains(unit)) {
//           return unit;
//         }
//       }
//       return null;
//     } catch (e) {
//       AppLogger.e('Failed to extract unit from: $input', e, StackTrace.current);
//       return null;
//     }
//   }

//   /// Normalizes quantity to base unit (كيلو for weight, لتر for volume)
//   /// Returns normalized value and base unit
//   static Map<String, dynamic> normalizeQuantity(double quantity, String? unit) {
//     try {
//       if (unit == null || unit.isEmpty) {
//         return {
//           'normalizedQuantity': quantity,
//           'baseUnit': 'كيلو',
//           'category': 'weight',
//         };
//       }

//       final normalizedUnit = unit.toLowerCase().trim();
//       final category = unitCategories[normalizedUnit] ?? 'weight';

//       if (category == 'weight') {
//         // Convert everything to kilograms
//         if (['جم', 'جرام', 'غرام'].contains(normalizedUnit)) {
//           return {
//             'normalizedQuantity': quantity / 1000.0,
//             'baseUnit': 'كيلو',
//             'category': 'weight',
//           };
//         } else if (['كيلو', 'كج', 'كغ'].contains(normalizedUnit)) {
//           return {
//             'normalizedQuantity': quantity,
//             'baseUnit': 'كيلو',
//             'category': 'weight',
//           };
//         } else {
//           // Other weight units (رطل, أونصة, etc.)
//           final factor = getConversionFactor(normalizedUnit);
//           return {
//             'normalizedQuantity': (quantity * factor) / 1000.0,
//             'baseUnit': 'كيلو',
//             'category': 'weight',
//           };
//         }
//       } else {
//         // Convert everything to liters (volume)
//         if (['مل', 'ملي'].contains(normalizedUnit)) {
//           return {
//             'normalizedQuantity': quantity / 1000.0,
//             'baseUnit': 'لتر',
//             'category': 'volume',
//           };
//         } else if (['لتر', 'ل'].contains(normalizedUnit)) {
//           return {
//             'normalizedQuantity': quantity,
//             'baseUnit': 'لتر',
//             'category': 'volume',
//           };
//         } else {
//           // Other volume units (كوب, ملعقة, etc.)
//           final factor = getConversionFactor(normalizedUnit);
//           return {
//             'normalizedQuantity': (quantity * factor) / 1000.0,
//             'baseUnit': 'لتر',
//             'category': 'volume',
//           };
//         }
//       }
//     } catch (e) {
//       AppLogger.e('[v0] Failed to normalize quantity', e, StackTrace.current);
//       return {
//         'normalizedQuantity': quantity,
//         'baseUnit': 'كيلو',
//         'category': 'weight',
//       };
//     }
//   }
// }
