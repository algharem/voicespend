import 'dart:async';
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../parser/expense_parser.dart';
import '../../utils/app_logger.dart';

/// JSON schema for AI parsed expense response
class AIParsedExpense {
  final double? amount;
  final String? currency;
  final String? category;
  final DateTime? date;
  final String? merchant;
  final String? description;
  final double confidence;
  final String? source;

  AIParsedExpense({
    this.amount,
    this.currency,
    this.category,
    this.date,
    this.merchant,
    this.description,
    this.confidence = 0.0,
    this.source = 'ai',
  });

  factory AIParsedExpense.fromJson(Map<String, dynamic> json) {
    try {
      return AIParsedExpense(
        amount: _parseDouble(json['amount']),
        currency: json['currency'] as String?,
        category: json['category'] as String?,
        date: json['date'] != null ? DateTime.tryParse(json['date']) : null,
        merchant: json['merchant'] as String?,
        description: json['description'] as String?,
        confidence: _parseDouble(json['confidence']) ?? 0.8,
        source: 'ai',
      );
    } catch (e) {
      AppLogger.e('[v0] Error parsing AI response JSON', e, StackTrace.current);
      return AIParsedExpense(confidence: 0.0);
    }
  }

  static double? _parseDouble(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  /// Convert to ParsedExpense entity
  ParsedExpense toParsedExpense(String transcript) {
    return ParsedExpense(
      amount: amount,
      currency: currency,
      category: category,
      description: description ?? merchant,
      date: date ?? DateTime.now(),
      merchant: merchant,
      rawTranscript: transcript,
      confidenceScores: {
        'overall': confidence,
        'amount': amount != null ? 0.9 : 0.0,
        'category': category != null ? 0.8 : 0.0,
      },
    );
  }

  Map<String, dynamic> toJson() => {
        'amount': amount,
        'currency': currency,
        'category': category,
        'date': date?.toIso8601String(),
        'merchant': merchant,
        'description': description,
        'confidence': confidence,
      };
}

class AIParserService {
  static AIParserService? _instance;
  late final String _apiKey;
  final Duration timeout;
  static const String _groqApiUrl =
      'https://api.groq.com/openai/v1/chat/completions';
  static const String _model = 'llama-3.1-70b-versatile';
  static const String _defaultCurrency = 'USD';

  AIParserService._({this.timeout = const Duration(seconds: 8)}) {
    _apiKey = dotenv.env['GROQ_API_KEY'] ?? '';
    if (_apiKey.isEmpty) {
      throw Exception(
          '[v0] GROQ_API_KEY not found in .env file. Please add it before using AI parser.');
    }
  }

  factory AIParserService() {
    _instance ??= AIParserService._();
    return _instance!;
  }

  /// Parse expense from transcript using Groq (Llama 3.1)
  /// Returns AIParsedExpense on success, null on failure/timeout
  Future<AIParsedExpense?> parseExpense(String transcript) async {
    if (transcript.isEmpty) {
      AppLogger.w('[v0] Empty transcript provided to AI parser');
      return null;
    }

    try {
      AppLogger.d(
          '[v0] AI Parser: Starting Groq call with Llama 3.1 for: $transcript');

      final prompt = _buildPrompt(transcript);
      final response = await _makeGroqRequest(prompt).timeout(
        timeout,
        onTimeout: () {
          throw TimeoutException(
              '[v0] AI parser timeout after ${timeout.inSeconds}s');
        },
      );

      if (response == null) {
        AppLogger.w('[v0] AI parser returned null response');
        return null;
      }

      final result = AIParsedExpense.fromJson(response);

      AppLogger.d(
          '[v0] AI Parser result: amount=${result.amount}, category=${result.category}, confidence=${result.confidence}');
      return result;
    } on TimeoutException catch (e) {
      AppLogger.w('[v0] AI parser timeout: ${e.message}');
      return null;
    } catch (e, stack) {
      AppLogger.e('[v0] AI parser error', e, stack);
      return null;
    }
  }

  Future<Map<String, dynamic>?> _makeGroqRequest(String prompt) async {
    try {
      final response = await http.post(
        Uri.parse(_groqApiUrl),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': _model,
          'messages': [
            {
              'role': 'system',
              'content':
                  'You are an expert financial assistant that parses expense transcripts and returns JSON only.',
            },
            {
              'role': 'user',
              'content': prompt,
            }
          ],
          'temperature': 0.1,
          'max_tokens': 500,
        }),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final message = json['choices']?[0]?['message']?['content'] as String?;

        if (message == null || message.isEmpty) {
          AppLogger.w('[v0] Groq returned empty message');
          return null;
        }

        final cleanedJson = _stripMarkdownCodeBlocks(message);
        final parsed = jsonDecode(cleanedJson) as Map<String, dynamic>;
        return parsed;
      } else {
        AppLogger.w(
            '[v0] Groq API error: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e, stack) {
      AppLogger.e('[v0] Groq request failed', e, stack);
      return null;
    }
  }

  String _buildPrompt(String transcript) {
    return '''Parse the following expense transcript and extract structured financial data.

TRANSCRIPT: "$transcript"

Return ONLY a valid JSON object (no markdown, no code blocks, no additional text) with this exact structure:
{
  "amount": <number or null>,
  "currency": "<ISO 4217 code like USD, EUR, YER>",
  "category": "<one of: Food, Transport, Entertainment, Shopping, Bills, Health, Education, Other>",
  "date": "<ISO 8601 date string or null>",
  "merchant": "<store/restaurant name or null>",
  "description": "<short description or null>",
  "confidence": <0.0 to 1.0 confidence score>
}

Rules:
- If amount is mentioned, extract it as a number
- Auto-detect currency from context (default: USD)
- Map to closest category from the list
- Use today's date if no date mentioned
- confidence should reflect how confident you are (0.0-1.0)
- Return null for fields you cannot confidently determine
- Always return valid JSON only, no other text''';
  }

  String _stripMarkdownCodeBlocks(String text) {
    // Remove markdown code blocks if present
    String cleaned = text
        .replaceFirst(RegExp(r'^```json\s*'), '')
        .replaceFirst(RegExp(r'\s*```$'), '')
        .replaceFirst(RegExp(r'^```\s*'), '')
        .replaceFirst(RegExp(r'\s*```$'), '')
        .trim();
    return cleaned;
  }
}
