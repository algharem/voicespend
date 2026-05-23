import '../entities/expense_entity.dart';

abstract class ExpenseRepository {
  Future<List<ExpenseEntity>> getAllExpenses();
  Future<List<ExpenseEntity>> getExpensesByDateRange(
      DateTime start, DateTime end);
  Future<List<ExpenseEntity>> getExpensesByCategory(String categoryId);
  Future<List<ExpenseEntity>> getTodayExpenses();
  Future<ExpenseEntity?> getExpenseById(String id);
  Future<void> addExpense(ExpenseEntity expense);
  Future<void> updateExpense(ExpenseEntity expense);
  Future<void> deleteExpense(String id);
  Future<Map<String, double>> getCategoryTotals(DateTime start, DateTime end);
  Future<double> getTotalSpending(DateTime start, DateTime end);
  Future<double> getMonthlyTotal();
  Future<List<ExpenseEntity>> searchExpenses(String query);
}
