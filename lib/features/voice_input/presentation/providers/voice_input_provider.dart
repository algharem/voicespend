// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:uuid/uuid.dart';
// import 'package:voicespend/features/voice_input/presentation/providers/voice_provider.dart';
// import '../../../../core/services/voice_service.dart';
// import '../../../../core/services/nlp_parser_service.dart';
// import '../../../../domain/entities/expense_entity.dart';
// import '../../../../data/repositories/expense_repository_impl.dart';

// final voiceInputProvider =
//     StateNotifierProvider<VoiceInputNotifier, VoiceInputState>((ref) {
//   return VoiceInputNotifier(
//     voiceService: ref.read(voiceServiceProvider),
//     nlpParser: ref.read(nlpParserProvider),
//     repository: ExpenseRepositoryImpl(),
//   );
// });

// class VoiceInputState {
//   final bool isListening;
//   final String transcript;
//   final ParsedExpense? parsedExpense;
//   final bool isProcessing;
//   final String? error;

//   const VoiceInputState({
//     this.isListening = false,
//     this.transcript = '',
//     this.parsedExpense,
//     this.isProcessing = false,
//     this.error,
//   });

//   VoiceInputState copyWith({
//     bool? isListening,
//     String? transcript,
//     ParsedExpense? parsedExpense,
//     bool? isProcessing,
//     String? error,
//   }) {
//     return VoiceInputState(
//       isListening: isListening ?? this.isListening,
//       transcript: transcript ?? this.transcript,
//       parsedExpense: parsedExpense ?? this.parsedExpense,
//       isProcessing: isProcessing ?? this.isProcessing,
//       error: error ?? this.error,
//     );
//   }
// }

// class VoiceInputNotifier extends StateNotifier<VoiceInputState> {
//   final VoiceService _voiceService;
//   final NLPParserService _nlpParser;
//   final ExpenseRepositoryImpl _repository;

//   VoiceInputNotifier({
//     required VoiceService voiceService,
//     required NLPParserService nlpParser,
//     required ExpenseRepositoryImpl repository,
//   })  : _voiceService = voiceService,
//         _nlpParser = nlpParser,
//         _repository = repository,
//         super(const VoiceInputState());

//   Future<void> toggleListening() async {
//     if (state.isListening) {
//       await _stopListening();
//     } else {
//       await _startListening();
//     }
//   }

//   Future<void> _startListening() async {
//     state = state.copyWith(
//         isListening: true, transcript: '', parsedExpense: null, error: null);

//     try {
//       await _voiceService.startListening(
//         onResult: (text) {
//           state = state.copyWith(transcript: text);
//           _parseTranscript(text);
//         },
//         localeId: 'en_US', // Can be dynamic based on settings
//       );
//     } catch (e) {
//       state = state.copyWith(
//         isListening: false,
//         error: 'Failed to start listening: $e',
//       );
//     }
//   }

//   Future<void> _stopListening() async {
//     await _voiceService.stopListening();
//     state = state.copyWith(isListening: false);
//   }

//   void _parseTranscript(String text) {
//     final parsed = _nlpParser.parse(text);
//     state = state.copyWith(parsedExpense: parsed);
//   }

//   Future<void> saveExpense() async {
//     if (state.parsedExpense?.amount == null) return;

//     final expense = ExpenseEntity(
//       id: const Uuid().v4(),
//       amount: state.parsedExpense!.amount!,
//       currency: state.parsedExpense!.currency ?? 'USD',
//       categoryId: state.parsedExpense!.category ?? 'Other',
//       description: state.parsedExpense!.description ??
//           state.parsedExpense!.rawText ??
//           '',
//       expenseDate: state.parsedExpense!.date ?? DateTime.now(),
//       createdAt: DateTime.now(),
//       merchantName: state.parsedExpense!.merchant,
//     );

//     await _repository.addExpense(expense);
//     state = const VoiceInputState(); // Reset
//   }
// }
