import '../entities/expense_entity.dart';
import '../repositories/expense_repository.dart';

class SearchExpensesUseCase {
  final ExpenseRepository _repository;

  SearchExpensesUseCase(this._repository);

  Future<List<ExpenseEntity>> call(String query) async {
    return await _repository.searchExpenses(query);
  }
}
