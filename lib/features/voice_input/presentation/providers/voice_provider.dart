import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/parser/expense_parser.dart';
import '../../../../core/services/voice_service.dart';
import '../../../../core/services/product_parser.dart';
import '../../../../core/services/ai/hybrid_expense_parser.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../data/repositories/product_repository_impl.dart';

final voiceServiceProvider = Provider<VoiceService>((ref) {
  final service = VoiceService();
  ref.onDispose(() => service.dispose());
  return service;
});

final productParserProvider = Provider<ProductParser>((ref) {
  return ProductParser(productRepo: ProductRepositoryImpl());
});

final voiceStateProvider = StreamProvider<VoiceProcessingState>((ref) {
  final service = ref.watch(voiceServiceProvider);
  return service.stateStream;
});

final transcriptProvider = StreamProvider<String>((ref) {
  final service = ref.watch(voiceServiceProvider);
  return service.transcriptStream;
});

final finalTranscriptProvider = StreamProvider<String>((ref) {
  final service = ref.watch(voiceServiceProvider);
  return service.finalTranscriptStream;
});

final parsedExpenseProvider =
    StateNotifierProvider<ParsedExpenseNotifier, AsyncValue<ParsedExpense?>>(
        (ref) {
  return ParsedExpenseNotifier();
});

class ParsedExpenseNotifier extends StateNotifier<AsyncValue<ParsedExpense?>> {
  ParsedExpenseNotifier() : super(const AsyncValue.data(null));

  Future<void> parse(String transcript, ProductParser productParser) async {
    state = const AsyncValue.loading();
    try {
      AppLogger.d('[v0] Starting expense parsing for: $transcript');

      // First, do regular parsing
      var parsed = ExpenseParser.parse(transcript);
      AppLogger.d(
          '[v0] Regular parse result - Amount: ${parsed.amount}, Category: ${parsed.category}');

      // Check if transcript contains product keywords
      final hasProductKeywords =
          ExpenseParser.containsProductKeywords(transcript);
      AppLogger.d('[v0] Has product keywords: $hasProductKeywords');

      // Try product parsing if keywords are detected
      if (hasProductKeywords) {
        AppLogger.d('[v0] Attempting product parsing for: $transcript');
        try {
          final productResult = await productParser.parseProduct(transcript);
          AppLogger.d('[v0] Product parse result: $productResult');

          if (productResult.success) {
            final updatedAmount = productResult.totalPrice;
            final updatedCategory = productResult.category;
            final updatedDescription = productResult.productName;

            AppLogger.d(
                '[v0] Product parsing succeeded: amount=$updatedAmount, category=$updatedCategory, product=$updatedDescription');

            if (updatedAmount != null && updatedAmount > 0) {
              parsed = parsed.copyWith(
                amount: updatedAmount,
                category: updatedCategory,
                description: updatedDescription ?? parsed.description,
              );
            } else {
              AppLogger.w('[v0] Invalid totalPrice: $updatedAmount');
            }
          } else {
            AppLogger.w('[v0] Product parsing failed: ${productResult.error}');
          }
        } catch (e, stack) {
          AppLogger.e('[v0] Product parsing exception', e, stack);
        }
      }

      AppLogger.d(
          '[v0] Final parsed result - Amount: ${parsed.amount}, Category: ${parsed.category}, Description: ${parsed.description}');
      state = AsyncValue.data(parsed);
    } catch (e, stack) {
      AppLogger.e('[v0] Failed to parse expense', e, stack);
      state = AsyncValue.error(e, stack);
    }
  }

  void clear() {
    state = const AsyncValue.data(null);
  }

  /// Update parsed expense from hybrid parser result (AI or rule-based)
  void updateFromHybridResult(HybridParserResult result) {
    state = AsyncValue.data(result.expense);
    AppLogger.d(
        '[v0] Updated ParsedExpense from ${result.source}: ${result.expense}');
  }
}
