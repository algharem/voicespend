// TODO Implement this library.
import 'package:equatable/equatable.dart';

class BudgetEntity extends Equatable {
  final String id;
  final String categoryId;
  final double limit;
  final double spent;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;

  const BudgetEntity({
    required this.id,
    required this.categoryId,
    required this.limit,
    this.spent = 0,
    required this.startDate,
    required this.endDate,
    this.isActive = true,
  });

  double get remaining => limit - spent;
  double get percentageUsed => spent / limit;
  bool get isExceeded => spent > limit;
  bool get isNearLimit => percentageUsed >= 0.8;

  @override
  List<Object?> get props =>
      [id, categoryId, limit, spent, startDate, endDate, isActive];
}
