import '../repositories/expense_repository.dart';

class GetMonthlyTotalUseCase {
  final ExpenseRepository _repository;

  GetMonthlyTotalUseCase(this._repository);

  Future<double> call() async {
    return await _repository.getMonthlyTotal();
  }
}
