import 'package:voicespend/core/utils/app_logger.dart';

class FuzzyMatcher {
  /// Calculates Levenshtein distance between two strings
  /// Used to match product names with speech recognition errors
  static int levenshteinDistance(String s1, String s2) {
    final s1Lower = s1.toLowerCase();
    final s2Lower = s2.toLowerCase();

    if (s1Lower.isEmpty) return s2Lower.length;
    if (s2Lower.isEmpty) return s1Lower.length;

    final distances = List.generate(
      s1Lower.length + 1,
      (i) => List.generate(s2Lower.length + 1, (j) => 0),
    );

    for (int i = 0; i <= s1Lower.length; i++) distances[i][0] = i;
    for (int j = 0; j <= s2Lower.length; j++) distances[0][j] = j;

    for (int i = 1; i <= s1Lower.length; i++) {
      for (int j = 1; j <= s2Lower.length; j++) {
        final cost = s1Lower[i - 1] == s2Lower[j - 1] ? 0 : 1;
        distances[i][j] = [
          distances[i - 1][j] + 1, // deletion
          distances[i][j - 1] + 1, // insertion
          distances[i - 1][j - 1] + cost, // substitution
        ].reduce((a, b) => a < b ? a : b);
      }
    }

    return distances[s1Lower.length][s2Lower.length];
  }

  /// Calculates similarity score between 0 and 1
  /// 1.0 = perfect match, 0.0 = no similarity
  static double calculateSimilarity(String s1, String s2) {
    try {
      final distance = levenshteinDistance(s1, s2);
      final maxLength =
          (s1.length > s2.length ? s1.length : s2.length).toDouble();

      if (maxLength == 0) return 1.0;

      return 1.0 - (distance / maxLength);
    } catch (e) {
      AppLogger.e('Failed to calculate similarity', e, StackTrace.current);
      return 0.0;
    }
  }

  /// Finds best match from a list of candidates
  /// Returns match with similarity >= threshold
  static String? findBestMatch(String input, List<String> candidates,
      {double threshold = 0.7}) {
    try {
      if (candidates.isEmpty) return null;

      String? bestMatch;
      double bestScore = threshold;

      for (final candidate in candidates) {
        final score = calculateSimilarity(input, candidate);
        if (score > bestScore) {
          bestScore = score;
          bestMatch = candidate;
        }
      }

      return bestMatch;
    } catch (e) {
      AppLogger.e('Failed to find best match', e, StackTrace.current);
      return null;
    }
  }

  /// Ranks candidates by similarity score
  static List<MapEntry<String, double>> rankCandidates(
    String input,
    List<String> candidates,
  ) {
    try {
      final scored = <MapEntry<String, double>>[];

      for (final candidate in candidates) {
        final score = calculateSimilarity(input, candidate);
        scored.add(MapEntry(candidate, score));
      }

      scored.sort((a, b) => b.value.compareTo(a.value));
      return scored;
    } catch (e) {
      AppLogger.e('Failed to rank candidates', e, StackTrace.current);
      return [];
    }
  }
}
