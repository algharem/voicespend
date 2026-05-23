import '../entities/expense_entity.dart';
import '../repositories/expense_repository.dart';

class GetAllExpensesUseCase {
  final ExpenseRepository _repository;

  GetAllExpensesUseCase(this._repository);

  Future<List<ExpenseEntity>> call() async {
    return await _repository.getAllExpenses();
  }
}
