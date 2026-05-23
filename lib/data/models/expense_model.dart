import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/expense_entity.dart';

part 'expense_model.g.dart';

@HiveType(typeId: 0)
class ExpenseModel extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final double amount;
  @HiveField(2)
  final String currency;
  @HiveField(3)
  final String categoryId;
  @HiveField(4)
  final String description;
  @HiveField(5)
  final DateTime expenseDate;
  @HiveField(6)
  final DateTime createdAt;
  @HiveField(7)
  final String? familyMemberId;
  @HiveField(8)
  final String? merchantName;
  @HiveField(9)
  final String? voiceTranscript;
  @HiveField(10)
  final bool isSynced;
  @HiveField(11)
  final List<String>? tags;
  @HiveField(12)
  final TransactionType transactionType;
  @HiveField(13)
  final String? walletId;

  ExpenseModel({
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

  factory ExpenseModel.fromEntity(ExpenseEntity entity) => ExpenseModel(
        id: entity.id,
        amount: entity.amount,
        currency: entity.currency,
        categoryId: entity.categoryId,
        description: entity.description,
        expenseDate: entity.expenseDate,
        createdAt: entity.createdAt,
        familyMemberId: entity.familyMemberId,
        merchantName: entity.merchantName,
        voiceTranscript: entity.voiceTranscript,
        isSynced: entity.isSynced,
        tags: entity.tags,
        transactionType: entity.transactionType,
        walletId: entity.walletId,
      );

  ExpenseEntity toEntity() => ExpenseEntity(
        id: id,
        amount: amount,
        currency: currency,
        categoryId: categoryId,
        description: description,
        expenseDate: expenseDate,
        createdAt: createdAt,
        familyMemberId: familyMemberId,
        merchantName: merchantName,
        voiceTranscript: voiceTranscript,
        isSynced: isSynced,
        tags: tags,
        transactionType: transactionType,
        walletId: walletId,
      );
}
