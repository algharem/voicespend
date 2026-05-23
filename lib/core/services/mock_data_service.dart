import 'dart:math';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/expense_model.dart';
import '../../data/models/category_model.dart';
import '../../data/local/hive_boxes.dart';

class MockDataService {
  static final Random _random = Random();
  static const String _mockDataKey = 'mock_data_seeded';

  static Future<void> seedMockDataIfNeeded() async {
    debugPrint(
        '=========================== seedMockDataIfNeeded ====================');

    try {
      // final settingsBox = Hive.box('settings');
      final expensesBox = Hive.box<ExpenseModel>(HiveBoxes.expenses);

      // Check if mock data already seeded
      // final isSeeded = settingsBox.get(_mockDataKey, defaultValue: false);

      // if (isSeeded) {
      //   print('[v0] Mock data already seeded');
      //   return;
      // }

      print('[v0] Seeding mock data...');

      // Add 90 days of mock expenses
      final now = DateTime.now();
      final expenses = <ExpenseModel>[];

      for (int i = 90; i >= 0; i--) {
        final date = now.subtract(Duration(days: i));

        // 3-10 transactions per day
        final transactionsPerDay = _random.nextInt(8) + 3;

        for (int j = 0; j < transactionsPerDay; j++) {
          final expense = _generateRandomExpense(date);
          expenses.add(expense);
        }
      }

      // Save all expenses
      for (var expense in expenses) {
        await expensesBox.put(expense.id, expense);
      }

      // Mark as seeded
      // await settingsBox.put(_mockDataKey, false);

      print(
          '[v0] Mock data seeded successfully: ${expenses.length} expenses added');
    } catch (e) {
      print('[v0] Error seeding mock data: $e');
    }
  }

  static ExpenseModel _generateRandomExpense(DateTime date) {
    // debugPrint(
    // '===========================_generateRandomExpense====================');
    final categories = [
      'الطعام',
      'المواصلات',
      'الإنترنت',
      'الكهرباء',
      'الماء',
      'إيجار',
      'تحويلات',
      'تسوق',
      'مطاعم',
      'وقود',
      'صحة',
      'تعليم',
      'اتصالات',
      'ترفيه',
      'بقالة'
    ];

    final descriptions = [
      'اشتريت مواد غذائية من البقالة',
      'دفعت فاتورة الإنترنت',
      'وقود للسيارة',
      'أجرة التاكسي',
      'وجبة غداء من مطعم',
      'فاتورة الكهرباء',
      'شراء ملابس',
      'عملية تحويل أموال',
      'فاتورة الماء',
      'دواء من الصيدلية',
      'رسوم دراسية',
      'بطاقة شحن هاتف',
      'تذاكر سينما',
      'فاتورة الإيجار',
      'عملية شراء من محل'
    ];

    final randomCategory = categories[_random.nextInt(categories.length)];
    final randomDescription =
        descriptions[_random.nextInt(descriptions.length)];

    // Yemeni Rial amounts (realistic range)
    final amount = _random.nextInt(50000) + 5000; // 5,000 - 55,000 YR

    // 85% expenses, 15% income
    final isExpense = _random.nextInt(100) < 85;

    // Random time during the day
    final hour = _random.nextInt(24);
    final minute = _random.nextInt(60);
    final dateTime = DateTime(
      date.year,
      date.month,
      date.day,
      hour,
      minute,
    );

    return ExpenseModel(
      id: const Uuid().v4(),
      amount: amount.toDouble(),
      currency: 'YER',
      categoryId: randomCategory,
      description: randomDescription,
      expenseDate: dateTime,
      createdAt: dateTime,
      transactionType:
          isExpense ? TransactionType.expense : TransactionType.income,
    );
  }

  static Future<void> clearMockData() async {
    try {
      final settingsBox = Hive.box('settings');
      final expensesBox = Hive.box<ExpenseModel>(HiveBoxes.expenses);

      await expensesBox.clear();
      await settingsBox.delete(_mockDataKey);

      print('[v0] Mock data cleared');
    } catch (e) {
      print('[v0] Error clearing mock data: $e');
    }
  }
}
