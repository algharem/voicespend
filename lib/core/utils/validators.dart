import '../errors/failures.dart';

class Validators {
  Validators._();

  static ValidationFailure? validateExpense({
    required double? amount,
    required String? category,
    required DateTime? date,
  }) {
    final errors = <String, String>{};

    if (amount == null || amount <= 0) {
      errors['amount'] = 'Amount must be greater than zero';
    }

    if (category == null || category.isEmpty) {
      errors['category'] = 'Category is required';
    }

    if (date == null) {
      errors['date'] = 'Date is required';
    }

    if (errors.isNotEmpty) {
      return ValidationFailure('Validation failed', errors: errors);
    }

    return null;
  }

  static bool isDuplicate(DateTime existingDate, DateTime newDate,
      double existingAmount, double newAmount,
      {double thresholdMinutes = 1.0}) {
    final timeDiff = existingDate.difference(newDate).inMinutes.abs();
    return timeDiff <= thresholdMinutes &&
        (existingAmount - newAmount).abs() < 0.01;
  }
}
