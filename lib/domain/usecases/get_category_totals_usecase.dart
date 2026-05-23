import '../repositories/expense_repository.dart';

class GetCategoryTotalsUseCase {
  final ExpenseRepository _repository;

  GetCategoryTotalsUseCase(this._repository);

  Future<Map<String, double>> call(DateTime start, DateTime end) async {
    return await _repository.getCategoryTotals(start, end);
  }
}
