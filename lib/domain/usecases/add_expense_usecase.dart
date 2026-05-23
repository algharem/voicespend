import '../entities/expense_entity.dart';
import '../repositories/expense_repository.dart';

class AddExpenseUseCase {
  final ExpenseRepository _repository;

  AddExpenseUseCase(this._repository);

  Future<void> call(ExpenseEntity expense) async {
    return await _repository.addExpense(expense);
  }
}
