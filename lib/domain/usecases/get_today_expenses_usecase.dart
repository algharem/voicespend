import '../entities/expense_entity.dart';
import '../repositories/expense_repository.dart';

class GetTodayExpensesUseCase {
  final ExpenseRepository _repository;

  GetTodayExpensesUseCase(this._repository);

  Future<List<ExpenseEntity>> call() async {
    return await _repository.getTodayExpenses();
  }
}
