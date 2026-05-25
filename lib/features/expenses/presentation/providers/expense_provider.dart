import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:voicespend/data/repositories/expense_repository_impl.dart';
import '../../../../domain/entities/expense_entity.dart';
import '../../../../domain/repositories/expense_repository.dart';
import '../../../../domain/usecases/add_expense_usecase.dart';
import '../../../../domain/usecases/delete_expense_usecase.dart';
import '../../../../domain/usecases/get_all_expenses_usecase.dart';
import '../../../../domain/usecases/search_expenses_usecase.dart';
// import '../../../data/repositories/expense_repository_impl.dart';

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return ExpenseRepositoryImpl();
});

final allExpensesProvider = FutureProvider<List<ExpenseEntity>>((ref) async {
  final repo = ref.watch(expenseRepositoryProvider);
  return await GetAllExpensesUseCase(repo).call();
});

final searchExpensesProvider =
    FutureProvider.family<List<ExpenseEntity>, String>((ref, query) async {
  final repo = ref.watch(expenseRepositoryProvider);
  return await SearchExpensesUseCase(repo).call(query);
});

final expenseActionsProvider = Provider<ExpenseActions>((ref) {
  final repo = ref.watch(expenseRepositoryProvider);
  return ExpenseActions(
    addExpense: AddExpenseUseCase(repo),
    deleteExpense: DeleteExpenseUseCase(repo),
  );
});

class ExpenseActions {
  final AddExpenseUseCase addExpense;
  final DeleteExpenseUseCase deleteExpense;

  ExpenseActions({
    required this.addExpense,
    required this.deleteExpense,
  });
}
