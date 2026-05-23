import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:voicespend/core/di/injection.dart';
import '../../../../domain/entities/expense_entity.dart';
import '../../../../domain/repositories/expense_repository.dart';

final dashboardProvider =
    StateNotifierProvider<DashboardNotifier, AsyncValue<DashboardData>>((ref) {
  return DashboardNotifier(getIt<ExpenseRepository>());
});

class DashboardData {
  final double todayTotal;
  final double weeklyTotal;
  final double monthlyTotal;
  final Map<String, double> categoryTotals;
  final List<ExpenseEntity> recentExpenses;

  DashboardData({
    required this.todayTotal,
    required this.weeklyTotal,
    required this.monthlyTotal,
    required this.categoryTotals,
    required this.recentExpenses,
  });
}

class DashboardNotifier extends StateNotifier<AsyncValue<DashboardData>> {
  final ExpenseRepository _repository;

  DashboardNotifier(ExpenseRepository repository) : _repository = repository, super(const AsyncValue.loading()) {
    loadDashboardData();
  }

  Future<void> loadDashboardData() async {
    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final weekStart = today.subtract(Duration(days: today.weekday - 1));
      final monthStart = DateTime(now.year, now.month, 1);

      final todayTotal = await _repository.getTotalSpending(today, now);
      final weeklyTotal = await _repository.getTotalSpending(weekStart, now);
      final monthlyTotal = await _repository.getTotalSpending(monthStart, now);
      final categoryTotals =
          await _repository.getCategoryTotals(monthStart, now);
      final recentExpenses =
          (await _repository.getAllExpenses()).take(10).toList();

      state = AsyncValue.data(DashboardData(
        todayTotal: todayTotal,
        weeklyTotal: weeklyTotal,
        monthlyTotal: monthlyTotal,
        categoryTotals: categoryTotals,
        recentExpenses: recentExpenses,
      ));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    await loadDashboardData();
  }
}
