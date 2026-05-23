import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:voicespend/core/di/injection.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../domain/entities/expense_entity.dart';
import '../../../../domain/repositories/category_repository.dart';
import '../../../expenses/presentation/providers/expense_provider.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return getIt<CategoryRepository>();
});

final analyticsProvider = FutureProvider<AnalyticsData>((ref) async {
  final expenseRepo = ref.watch(expenseRepositoryProvider);
  final categoryRepo = ref.watch(categoryRepositoryProvider);

  try {
    final now = DateTime.now();
    final monthStart = AppDateUtils.startOfMonth(now);
    final monthEnd = AppDateUtils.endOfMonth(now);
    final weekStart = AppDateUtils.startOfWeek(now);

    final allExpenses = await expenseRepo.getAllExpenses();
    final allCategories = await categoryRepo.getAllCategories();
    
    // Create a map of category ID to category name
    final categoryMap = <String, String>{};
    for (final category in allCategories) {
      categoryMap[category.id] = category.name;
    }

    final monthlyExpenses = allExpenses
        .where((e) =>
            !e.expenseDate.isBefore(monthStart) &&
            e.expenseDate.isBefore(monthEnd))
        .toList();

    final weeklyExpenses =
        allExpenses.where((e) => !e.expenseDate.isBefore(weekStart)).toList();

    final categoryTotals = <String, double>{};
    final dailyTotals = <DateTime, double>{};

    for (final expense in monthlyExpenses) {
      // Use category name if available, otherwise use ID
      final categoryKey = categoryMap[expense.categoryId] ?? expense.categoryId;
      categoryTotals[categoryKey] =
          (categoryTotals[categoryKey] ?? 0) + expense.amount;

      final day = DateTime(expense.expenseDate.year, expense.expenseDate.month,
          expense.expenseDate.day);
      dailyTotals[day] = (dailyTotals[day] ?? 0) + expense.amount;
    }

    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return AnalyticsData(
      totalMonthly: monthlyExpenses.fold(0.0, (sum, e) => sum + e.amount),
      totalWeekly: weeklyExpenses.fold(0.0, (sum, e) => sum + e.amount),
      transactionCount: monthlyExpenses.length,
      averageDaily: monthlyExpenses.isEmpty
          ? 0
          : monthlyExpenses.fold(0.0, (sum, e) => sum + e.amount) /
              (dailyTotals.length == 0 ? 1 : dailyTotals.length),
      topCategory:
          sortedCategories.isNotEmpty ? sortedCategories.first.key : null,
      topCategoryAmount:
          sortedCategories.isNotEmpty ? sortedCategories.first.value : 0,
      categoryBreakdown: categoryTotals,
      dailySpending: dailyTotals,
      recentExpenses: allExpenses.take(20).toList(),
    );
  } catch (e, stack) {
    AppLogger.e('Failed to load analytics', e, stack);
    rethrow;
  }
});

class AnalyticsData {
  final double totalMonthly;
  final double totalWeekly;
  final int transactionCount;
  final double averageDaily;
  final String? topCategory;
  final double topCategoryAmount;
  final Map<String, double> categoryBreakdown;
  final Map<DateTime, double> dailySpending;
  final List<ExpenseEntity> recentExpenses;

  AnalyticsData({
    required this.totalMonthly,
    required this.totalWeekly,
    required this.transactionCount,
    required this.averageDaily,
    required this.topCategory,
    required this.topCategoryAmount,
    required this.categoryBreakdown,
    required this.dailySpending,
    required this.recentExpenses,
  });
}
