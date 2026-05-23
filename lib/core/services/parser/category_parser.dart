import '../../constants/category_constants.dart';
import '../../utils/app_logger.dart';

class CategoryParser {
  CategoryParser._();

  static final Map<String, String> _keywordToCategory = {};

  static void initialize() {
    if (_keywordToCategory.isNotEmpty) return;

    for (final entry in CategoryConstants.defaultCategories.entries) {
      final categoryName = entry.value['name'] as String;
      final keywords = entry.value['keywords'] as List<String>;

      for (final keyword in keywords) {
        _keywordToCategory[keyword.toLowerCase()] = categoryName;
      }
    }

    AppLogger.i(
        'Category parser initialized with ${_keywordToCategory.length} keywords');
  }

  static String? parse(String text) {
    if (_keywordToCategory.isEmpty) initialize();

    final lowerText = text.toLowerCase();

    for (final entry in _keywordToCategory.entries) {
      if (lowerText.contains(entry.key)) {
        AppLogger.i(
            'Category matched: ${entry.value} via keyword: ${entry.key}');
        return entry.value;
      }
    }
// final words = text.split(RegExp(r'\s+'));
// return keywords.any(words.contains);

    final words = lowerText.split(RegExp(r'\s+'));
    for (final word in words) {
      final cleanWord = word.replaceAll(RegExp(r'[^a-zأ-ي]'), '');
      if (_keywordToCategory.containsKey(cleanWord)) {
        return _keywordToCategory[cleanWord];
      }
    }

    return null;
  }

  static double getConfidence(String text, String category) {
    if (_keywordToCategory.isEmpty) initialize();

    final lowerText = text.toLowerCase();
    int matches = 0;

    for (final entry in _keywordToCategory.entries) {
      if (entry.value == category && lowerText.contains(entry.key)) {
        matches++;
      }
    }

    return matches > 0 ? 0.7 + (matches * 0.1) : 0.0;
  }
}
