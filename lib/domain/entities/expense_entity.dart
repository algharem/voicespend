import 'package:equatable/equatable.dart';
import '../../core/constants/app_constants.dart';

class ExpenseEntity extends Equatable {
  final String id;
  final double amount;
  final String currency;
  final String categoryId;
  final String description;
  final DateTime expenseDate;
  final DateTime createdAt;
  final String? familyMemberId;
  final String? merchantName;
  final String? voiceTranscript;
  final bool isSynced;
  final List<String>? tags;
  final TransactionType transactionType;
  final String? walletId;

  const ExpenseEntity({
    required this.id,
    required this.amount,
    required this.currency,
    required this.categoryId,
    required this.description,
    required this.expenseDate,
    required this.createdAt,
    this.familyMemberId,
    this.merchantName,
    this.voiceTranscript,
    this.isSynced = false,
    this.tags,
    this.transactionType = TransactionType.expense,
    this.walletId,
  });

  ExpenseEntity copyWith({
    String? id,
    double? amount,
    String? currency,
    String? categoryId,
    String? description,
    DateTime? expenseDate,
    DateTime? createdAt,
    String? familyMemberId,
    String? merchantName,
    String? voiceTranscript,
    bool? isSynced,
    List<String>? tags,
    TransactionType? transactionType,
    String? walletId,
  }) =>
      ExpenseEntity(
        id: id ?? this.id,
        amount: amount ?? this.amount,
        currency: currency ?? this.currency,
        categoryId: categoryId ?? this.categoryId,
        description: description ?? this.description,
        expenseDate: expenseDate ?? this.expenseDate,
        createdAt: createdAt ?? this.createdAt,
        familyMemberId: familyMemberId ?? this.familyMemberId,
        merchantName: merchantName ?? this.merchantName,
        voiceTranscript: voiceTranscript ?? this.voiceTranscript,
        isSynced: isSynced ?? this.isSynced,
        tags: tags ?? this.tags,
        transactionType: transactionType ?? this.transactionType,
        walletId: walletId ?? this.walletId,
      );

  @override
  List<Object?> get props => [
        id,
        amount,
        currency,
        categoryId,
        description,
        expenseDate,
        createdAt,
        familyMemberId,
        merchantName,
        voiceTranscript,
        isSynced,
        tags,
        transactionType,
        walletId,
      ];
}
