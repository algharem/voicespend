import 'amount_parser.dart';
import 'currency_parser.dart';
import 'category_parser.dart';
import 'date_parser.dart';
import 'merchant_parser.dart';
import '../../utils/app_logger.dart';
import '../product_parser.dart';
import '../../services/parser/quantity_parser.dart';

class ParsedExpense {
  final double? amount;
  final String? currency;
  final String? category;
  final String? description;
  final DateTime? date;
  final String? merchant;
  final String? rawTranscript;
  final Map<String, double> confidenceScores;

  ParsedExpense({
    this.amount,
    this.currency,
    this.category,
    this.description,
    this.date,
    this.merchant,
    this.rawTranscript,
    this.confidenceScores = const {},
  });

  ParsedExpense copyWith({
    double? amount,
    String? currency,
    String? category,
    String? description,
    DateTime? date,
    String? merchant,
    String? rawTranscript,
    Map<String, double>? confidenceScores,
  }) {
    return ParsedExpense(
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      category: category ?? this.category,
      description: description ?? this.description,
      date: date ?? this.date,
      merchant: merchant ?? this.merchant,
      rawTranscript: rawTranscript ?? this.rawTranscript,
      confidenceScores: confidenceScores ?? this.confidenceScores,
    );
  }

  bool get isComplete => amount != null && category != null && date != null;
  bool get hasAmount => amount != null;
  bool get hasCategory => category != null;

  Map<String, dynamic> toJson() => {
        'amount': amount,
        'currency': currency,
        'category': category,
        'description': description,
        'date': date?.toIso8601String(),
        'merchant': merchant,
        'rawTranscript': rawTranscript,
        'confidenceScores': confidenceScores,
      };

  @override
  String toString() =>
      'ParsedExpense(amount: $amount, currency: $currency, category: $category, description: $description, date: $date, merchant: $merchant)';
}

class ExpenseParser {
  static ProductParser? _productParser;

  static void setProductParser(ProductParser parser) {
    _productParser = parser;
  }

  ExpenseParser._();

  static ParsedExpense parse(String transcript) {
    AppLogger.i('Parsing transcript: $transcript');

    var amount = AmountParser.parse(transcript);
    var currency = CurrencyParser.parse(transcript);
    var category = CategoryParser.parse(transcript);
    final date = DateParser.parse(transcript);
    final merchant = MerchantParser.parse(transcript);
    var description = _extractDescription(transcript, category);

    // Try product parsing if amount wasn't detected
    if (amount == null && _productParser != null) {
      AppLogger.d('Attempting product parsing for: $transcript');
      // We'll handle async parsing in the voice provider
      // For now, check if transcript contains product keywords
      if (containsProductKeywords(transcript)) {
        AppLogger.d('Detected product keywords in transcript');
      }
    }

    // Ensure currency defaults to YER for Yemeni Rial if not detected
    currency ??= 'YER';

    final confidenceScores = <String, double>{
      'amount': amount != null ? 0.95 : 0.0,
      'currency': currency != null ? 0.9 : 0.5,
      'category': category != null
          ? CategoryParser.getConfidence(transcript, category!)
          : 0.0,
      'date': date != null ? 0.9 : 0.0,
      'merchant': merchant != null ? 0.8 : 0.0,
    };

    final result = ParsedExpense(
      amount: amount,
      currency: currency,
      category: category,
      description: description,
      date: date,
      merchant: merchant,
      rawTranscript: transcript,
      confidenceScores: confidenceScores,
    );

    AppLogger.i('Parse result: $result');
    return result;
  }

  static bool containsProductKeywords(String text) {
    final arabicQuantityAndProductKeywords = [
      'نص',
      'ربع',
      'كيلو',
      'جم',
      'جرام',
      'لتر',
      'مل',
      'كوب',
      'باكت',
      'دبة',
      'علبة',
      'بن', // coffee
      'سكر', // sugar
      'أرز', // rice
      'شاي', // tea
      'دقيق', // flour
      'زيت', // oil
      'ملح', // salt
      'فلفل', // pepper
    ];
    return arabicQuantityAndProductKeywords
        .any((keyword) => text.contains(keyword));
  }

  static String? _extractDescription(String text, String? category) {
    String cleaned = text.toLowerCase();

    cleaned = cleaned.replaceAll(RegExp(r'\d+(?:\.\d{1,2})?'), '');

    final wordsToRemove = [
      'spent',
      'paid',
      'bought',
      'purchased',
      'for',
      'on',
      'at',
      'from',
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
      'من',
      'على',
      'لـ',
      'بـ',
    ];

    for (final word in wordsToRemove) {
      cleaned = cleaned.replaceAll(RegExp(word, caseSensitive: false), '');
    }

    cleaned = cleaned.replaceAll(RegExp(r'[\$\€\£\.\,]'), '');
    cleaned = cleaned.trim();
    cleaned = cleaned.replaceAll(RegExp(r'\s+'), ' ');

    return cleaned.isNotEmpty ? cleaned : category?.toLowerCase();
  }

  static bool shouldRequestConfirmation(ParsedExpense parsed) {
    if (!parsed.isComplete) return true;

    if ((parsed.confidenceScores['amount'] ?? 0) < 0.8) return true;
    if ((parsed.confidenceScores['category'] ?? 0) < 0.6) return true;

    return false;
  }
}
