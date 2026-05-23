import '../../core/services/parser/expense_parser.dart';
import '../repositories/expense_repository.dart';

class ParseVoiceExpenseUseCase {
  final ExpenseRepository _repository;

  ParseVoiceExpenseUseCase(this._repository);

  ParsedExpense call(String transcript) {
    return ExpenseParser.parse(transcript);
  }
}
