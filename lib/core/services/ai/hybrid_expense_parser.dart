import 'ai_parser_service.dart';
import '../parser/expense_parser.dart';
import '../product_parser.dart';
import '../../utils/app_logger.dart';

enum ParserSource { ai, ruleBased }

class HybridParserResult {
  final ParsedExpense expense;
  final ParserSource source;
  final double confidence;
  final String? error;

  HybridParserResult({
    required this.expense,
    required this.source,
    required this.confidence,
    this.error,
  });

  bool get isSuccessful => error == null;
  bool get isHighConfidence => confidence >= 0.7;

  @override
  String toString() =>
      'HybridParserResult(source: $source, confidence: $confidence, isHighConfidence: $isHighConfidence, amount: ${expense.amount})';
}

/// Hybrid parser that attempts AI first, falls back to rule-based with product catalog lookup
class HybridExpenseParser {
  final AIParserService aiParser;
  final ProductParser? productParser;
  final bool enableAiParsing;

  HybridExpenseParser({
    AIParserService? aiParserService,
    this.productParser,
    this.enableAiParsing = false,
  }) : aiParser = aiParserService ?? AIParserService();

  /// Parse expense from transcript with optional AI, always with rule-based fallback
  ///
  /// Flow:
  /// 1. If AI is disabled in settings, skip to rule-based parsing
  /// 2. If AI enabled, try Groq Llama 3.1 parsing (8s timeout, handles network/rate limit errors)
  /// 3. If AI succeeds with high confidence (>=0.5), use result
  /// 4. If AI fails or low confidence, use rule-based parser as fallback
  /// 5. Always return a ParsedExpense result (never null)
  Future<HybridParserResult> parseExpense(String transcript) async {
    AppLogger.d(
        '[v0] HybridParser: Starting parse for: $transcript (AI enabled: $enableAiParsing)');

    // Step 1: Try AI parsing only if enabled
    if (enableAiParsing) {
      final aiResult = await aiParser.parseExpense(transcript);

      if (aiResult != null && aiResult.confidence >= 0.5) {
        AppLogger.d(
            '[v0] HybridParser: Using AI result (confidence: ${aiResult.confidence})');
        return HybridParserResult(
          expense: aiResult.toParsedExpense(transcript),
          source: ParserSource.ai,
          confidence: aiResult.confidence,
        );
      }
    }

    // Step 2: Always fallback to rule-based parser (AI disabled or AI failed)
    AppLogger.d(
        '[v0] HybridParser: Using rule-based parser (AI disabled: ${!enableAiParsing})');
    try {
      var ruleBasedExpense = ExpenseParser.parse(transcript);
      AppLogger.d(
          '[v0] HybridParser: Initial rule-based result: amount=${ruleBasedExpense.amount}, category=${ruleBasedExpense.category}');

      // Step 3: Try product catalog lookup if amount is missing or category is detected
      // This extracts product names, finds prices, and calculates total cost
      if (productParser != null &&
          (ruleBasedExpense.amount == null ||
              ruleBasedExpense.category != null)) {
        AppLogger.d('[v0] HybridParser: Attempting product catalog lookup');
        try {
          final productResult = await productParser!.parseProduct(transcript);

          if (productResult.success && productResult.totalPrice != null) {
            AppLogger.d(
                '[v0] HybridParser: Product found: ${productResult.productName}, totalPrice: ${productResult.totalPrice}');

            // Use product parser results to enhance the expense
            ruleBasedExpense = ruleBasedExpense.copyWith(
              amount: productResult.totalPrice,
              category: productResult.category ?? ruleBasedExpense.category,
              description: productResult.productName,
            );
          } else {
            AppLogger.d(
                '[v0] HybridParser: Product lookup failed: ${productResult.error}');
          }
        } catch (e, stack) {
          AppLogger.d('[v0] HybridParser: Product parser exception: $e');
          // Continue with rule-based result even if product lookup fails
        }
      }

      // Calculate confidence based on which fields were extracted
      double confidence = 0.3; // Base confidence for rule-based
      if (ruleBasedExpense.amount != null) confidence += 0.3;
      if (ruleBasedExpense.category != null) confidence += 0.2;
      if (ruleBasedExpense.date != null) confidence += 0.2;

      AppLogger.d(
          '[v0] HybridParser: Final rule-based result (confidence: $confidence): amount=${ruleBasedExpense.amount}, category=${ruleBasedExpense.category}');

      return HybridParserResult(
        expense: ruleBasedExpense,
        source: ParserSource.ruleBased,
        confidence: confidence,
      );
    } catch (e, stack) {
      AppLogger.e('[v0] HybridParser: Rule-based parser failed', e, stack);

      // Last resort: return empty expense
      return HybridParserResult(
        expense: ParsedExpense(rawTranscript: transcript),
        source: ParserSource.ruleBased,
        confidence: 0.0,
        error: 'Rule-based parsing failed: $e',
      );
    }
  }
}

// import 'ai_parser_service.dart';
// import '../parser/expense_parser.dart';
// import '../../utils/app_logger.dart';

// enum ParserSource { ai, ruleBased }

// class HybridParserResult {
//   final ParsedExpense expense;
//   final ParserSource source;
//   final double confidence;
//   final String? error;

//   HybridParserResult({
//     required this.expense,
//     required this.source,
//     required this.confidence,
//     this.error,
//   });

//   bool get isSuccessful => error == null;
//   bool get isHighConfidence => confidence >= 0.7;

//   @override
//   String toString() => 
//     'HybridParserResult(source: $source, confidence: $confidence, isHighConfidence: $isHighConfidence, amount: ${expense.amount})';
// }

// /// Hybrid parser that attempts AI first, falls back to rule-based
// class HybridExpenseParser {
//   final AIParserService aiParser;
//   final bool enableAiParsing;

//   HybridExpenseParser({
//     AIParserService? aiParserService,
//     this.enableAiParsing = false,
//   }) : aiParser = aiParserService ?? AIParserService();

//   /// Parse expense from transcript with optional AI, always with rule-based fallback
//   /// 
//   /// Flow:
//   /// 1. If AI is disabled in settings, skip to rule-based parsing
//   /// 2. If AI enabled, try Groq Llama 3.1 parsing (8s timeout, handles network/rate limit errors)
//   /// 3. If AI succeeds with high confidence (>=0.5), use result
//   /// 4. If AI fails or low confidence, use rule-based parser as fallback
//   /// 5. Always return a ParsedExpense result (never null)
//   Future<HybridParserResult> parseExpense(String transcript) async {
//     AppLogger.d('[v0] HybridParser: Starting parse for: $transcript (AI enabled: $enableAiParsing)');

//     // Step 1: Try AI parsing only if enabled
//     if (enableAiParsing) {
//       final aiResult = await aiParser.parseExpense(transcript);

//       if (aiResult != null && aiResult.confidence >= 0.5) {
//         AppLogger.d('[v0] HybridParser: Using AI result (confidence: ${aiResult.confidence})');
//         return HybridParserResult(
//           expense: aiResult.toParsedExpense(transcript),
//           source: ParserSource.ai,
//           confidence: aiResult.confidence,
//         );
//       }
//     }

//     // Step 2: Always fallback to rule-based parser (AI disabled or AI failed)
//     AppLogger.d('[v0] HybridParser: Using rule-based parser (AI disabled: ${!enableAiParsing})');
//     try {
//       final ruleBasedExpense = ExpenseParser.parse(transcript);
      
//       // Calculate confidence based on which fields were extracted
//       double confidence = 0.3; // Base confidence for rule-based
//       if (ruleBasedExpense.amount != null) confidence += 0.3;
//       if (ruleBasedExpense.category != null) confidence += 0.2;
//       if (ruleBasedExpense.date != null) confidence += 0.2;

//       AppLogger.d('[v0] HybridParser: Rule-based result (confidence: $confidence)');
      
//       return HybridParserResult(
//         expense: ruleBasedExpense,
//         source: ParserSource.ruleBased,
//         confidence: confidence,
//       );
//     } catch (e, stack) {
//       AppLogger.e('[v0] HybridParser: Rule-based parser failed', e, stack);
      
//       // Last resort: return empty expense
//       return HybridParserResult(
//         expense: ParsedExpense(rawTranscript: transcript),
//         source: ParserSource.ruleBased,
//         confidence: 0.0,
//         error: 'Rule-based parsing failed: $e',
//       );
//     }
//   }
// }
