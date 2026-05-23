import 'package:hive/hive.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/app_logger.dart';
import '../../domain/entities/expense_entity.dart';
import '../../domain/repositories/expense_repository.dart';
import '../local/hive_boxes.dart';
import '../models/expense_model.dart';

@Injectable(as: ExpenseRepository)
class ExpenseRepositoryImpl implements ExpenseRepository {
  final Box<ExpenseModel> _expenseBox;

  ExpenseRepositoryImpl()
      : _expenseBox = Hive.box<ExpenseModel>(HiveBoxes.expenses);

  @override
  Future<List<ExpenseEntity>> getAllExpenses() async {
    try {
      return _expenseBox.values.map((m) => m.toEntity()).toList()
        ..sort((a, b) => b.expenseDate.compareTo(a.expenseDate));
    } catch (e, stack) {
      AppLogger.e('Failed to get all expenses', e, stack);
      throw DatabaseFailure('Failed to load expenses', stackTrace: stack);
    }
  }

  @override
  Future<List<ExpenseEntity>> getExpensesByDateRange(
      DateTime start, DateTime end) async {
    try {
      return _expenseBox.values
          .where((m) =>
              !m.expenseDate.isBefore(start) && m.expenseDate.isBefore(end))
          .map((m) => m.toEntity())
          .toList()
        ..sort((a, b) => b.expenseDate.compareTo(a.expenseDate));
    } catch (e, stack) {
      AppLogger.e('Failed to get expenses by date range', e, stack);
      throw DatabaseFailure('Failed to load expenses', stackTrace: stack);
    }
  }

  @override
  Future<List<ExpenseEntity>> getExpensesByCategory(String categoryId) async {
    try {
      return _expenseBox.values
          .where((m) => m.categoryId == categoryId)
          .map((m) => m.toEntity())
          .toList()
        ..sort((a, b) => b.expenseDate.compareTo(a.expenseDate));
    } catch (e, stack) {
      AppLogger.e('Failed to get expenses by category', e, stack);
      throw DatabaseFailure('Failed to load expenses', stackTrace: stack);
    }
  }

  @override
  Future<List<ExpenseEntity>> getTodayExpenses() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return getExpensesByDateRange(startOfDay, endOfDay);
  }

  @override
  Future<ExpenseEntity?> getExpenseById(String id) async {
    try {
      final model = _expenseBox.get(id);
      return model?.toEntity();
    } catch (e, stack) {
      AppLogger.e('Failed to get expense by id', e, stack);
      throw DatabaseFailure('Failed to load expense', stackTrace: stack);
    }
  }

  @override
  Future<void> addExpense(ExpenseEntity expense) async {
    try {
      final model = ExpenseModel.fromEntity(expense);
      await _expenseBox.put(expense.id, model);
      AppLogger.i('Expense added: ${expense.id}');
    } catch (e, stack) {
      AppLogger.e('Failed to add expense', e, stack);
      throw DatabaseFailure('Failed to save expense', stackTrace: stack);
    }
  }

  @override
  Future<void> updateExpense(ExpenseEntity expense) async {
    try {
      final model = ExpenseModel.fromEntity(expense);
      await _expenseBox.put(expense.id, model);
      AppLogger.i('Expense updated: ${expense.id}');
    } catch (e, stack) {
      AppLogger.e('Failed to update expense', e, stack);
      throw DatabaseFailure('Failed to update expense', stackTrace: stack);
    }
  }

  @override
  Future<void> deleteExpense(String id) async {
    try {
      await _expenseBox.delete(id);
      AppLogger.i('Expense deleted: $id');
    } catch (e, stack) {
      AppLogger.e('Failed to delete expense', e, stack);
      throw DatabaseFailure('Failed to delete expense', stackTrace: stack);
    }
  }

  @override
  Future<Map<String, double>> getCategoryTotals(
      DateTime start, DateTime end) async {
    try {
      final expenses = await getExpensesByDateRange(start, end);
      final totals = <String, double>{};

      for (final expense in expenses) {
        totals[expense.categoryId] =
            (totals[expense.categoryId] ?? 0) + expense.amount;
      }

      return totals;
    } catch (e, stack) {
      AppLogger.e('Failed to get category totals', e, stack);
      throw DatabaseFailure('Failed to calculate totals', stackTrace: stack);
    }
  }

  @override
  Future<double> getTotalSpending(DateTime start, DateTime end) async {
    try {
      final expenses = await getExpensesByDateRange(start, end);
      final total = expenses.fold<double>(0.0, (sum, e) => sum + e.amount);
      return total;
    } catch (e, stack) {
      AppLogger.e('Failed to get total spending', e, stack);
      throw DatabaseFailure('Failed to calculate total', stackTrace: stack);
    }
  }

  @override
  Future<double> getMonthlyTotal() async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
    return getTotalSpending(startOfMonth, endOfMonth);
  }

  @override
  Future<List<ExpenseEntity>> searchExpenses(String query) async {
    try {
      final lowerQuery = query.toLowerCase();
      return _expenseBox.values
          .where((m) =>
              m.description.toLowerCase().contains(lowerQuery) ||
              m.categoryId.toLowerCase().contains(lowerQuery) ||
              m.amount.toString().contains(lowerQuery) ||
              (m.merchantName?.toLowerCase().contains(lowerQuery) ?? false))
          .map((m) => m.toEntity())
          .toList()
        ..sort((a, b) => b.expenseDate.compareTo(a.expenseDate));
    } catch (e, stack) {
      AppLogger.e('Failed to search expenses', e, stack);
      throw DatabaseFailure('Search failed', stackTrace: stack);
    }
  }
}
