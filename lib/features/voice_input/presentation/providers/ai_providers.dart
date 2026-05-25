import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/ai/ai_parser_service.dart';
import '../../../../core/services/ai/hybrid_expense_parser.dart';
import '../../../../core/services/product_parser.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import './voice_provider.dart';

/// Singleton AI Parser Service provider
final aiParserServiceProvider = Provider<AIParserService>((ref) {
  try {
    AppLogger.d('[v0] Initializing AIParserService');
    return AIParserService();
  } catch (e) {
    AppLogger.e(
        '[v0] Failed to initialize AIParserService', e, StackTrace.current);
    rethrow;
  }
});

/// Singleton Hybrid Parser provider with AI setting and product catalog lookup
final hybridExpenseParserProvider = Provider<HybridExpenseParser>((ref) {
  final aiParser = ref.watch(aiParserServiceProvider);
  final productParser = ref.watch(productParserProvider);

  // Watch settings to get enableAiParsing preference
  final settings = ref.watch(settingsProvider).value;
  final enableAi = settings?.enableAiParsing ?? false;

  AppLogger.d(
      '[v0] HybridExpenseParser: AI parsing enabled=$enableAi, product parser available=${productParser != null}');
  return HybridExpenseParser(
    aiParserService: aiParser,
    productParser: productParser,
    enableAiParsing: enableAi,
  );
});

/// State notifier for hybrid parsing results
class HybridParsingNotifier
    extends StateNotifier<AsyncValue<HybridParserResult?>> {
  final HybridExpenseParser parser;

  HybridParsingNotifier({required this.parser})
      : super(const AsyncValue.data(null));

  Future<void> parse(String transcript) async {
    if (transcript.isEmpty) {
      AppLogger.w('[v0] Empty transcript provided');
      state = const AsyncValue.data(null);
      return;
    }

    state = const AsyncValue.loading();
    try {
      final result = await parser.parseExpense(transcript);
      AppLogger.d('[v0] Hybrid parse completed: $result');
      state = AsyncValue.data(result);
    } catch (e, stack) {
      AppLogger.e('[v0] Hybrid parsing error', e, stack);
      state = AsyncValue.error(e, stack);
    }
  }

  void clear() {
    state = const AsyncValue.data(null);
  }
}

/// State provider for hybrid parsing results
final hybridParsingProvider = StateNotifierProvider<HybridParsingNotifier,
    AsyncValue<HybridParserResult?>>(
  (ref) {
    final parser = ref.watch(hybridExpenseParserProvider);
    return HybridParsingNotifier(parser: parser);
  },
);

// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../../../../core/services/ai/ai_parser_service.dart';
// import '../../../../core/services/ai/hybrid_expense_parser.dart';
// import '../../../../core/utils/app_logger.dart';
// import '../../../settings/presentation/providers/settings_provider.dart';

// /// Singleton AI Parser Service provider
// final aiParserServiceProvider = Provider<AIParserService>((ref) {
//   try {
//     AppLogger.d('[v0] Initializing AIParserService');
//     return AIParserService();
//   } catch (e) {
//     AppLogger.e('[v0] Failed to initialize AIParserService', e, StackTrace.current);
//     rethrow;
//   }
// });

// /// Singleton Hybrid Parser provider with AI setting
// final hybridExpenseParserProvider = Provider<HybridExpenseParser>((ref) {
//   final aiParser = ref.watch(aiParserServiceProvider);
  
//   // Watch settings to get enableAiParsing preference
//   final settings = ref.watch(settingsProvider).value;
//   final enableAi = settings?.enableAiParsing ?? false;
  
//   AppLogger.d('[v0] HybridExpenseParser: AI parsing enabled=$enableAi');
//   return HybridExpenseParser(
//     aiParserService: aiParser,
//     enableAiParsing: enableAi,
//   );
// });

// /// State notifier for hybrid parsing results
// class HybridParsingNotifier extends StateNotifier<AsyncValue<HybridParserResult?>> {
//   final HybridExpenseParser parser;

//   HybridParsingNotifier({required this.parser})
//       : super(const AsyncValue.data(null));

//   Future<void> parse(String transcript) async {
//     if (transcript.isEmpty) {
//       AppLogger.w('[v0] Empty transcript provided');
//       state = const AsyncValue.data(null);
//       return;
//     }

//     state = const AsyncValue.loading();
//     try {
//       final result = await parser.parseExpense(transcript);
//       AppLogger.d('[v0] Hybrid parse completed: $result');
//       state = AsyncValue.data(result);
//     } catch (e, stack) {
//       AppLogger.e('[v0] Hybrid parsing error', e, stack);
//       state = AsyncValue.error(e, stack);
//     }
//   }

//   void clear() {
//     state = const AsyncValue.data(null);
//   }
// }

// /// State provider for hybrid parsing results
// final hybridParsingProvider = StateNotifierProvider<
//     HybridParsingNotifier,
//     AsyncValue<HybridParserResult?>>(
//   (ref) {
//     final parser = ref.watch(hybridExpenseParserProvider);
//     return HybridParsingNotifier(parser: parser);
//   },
// );
