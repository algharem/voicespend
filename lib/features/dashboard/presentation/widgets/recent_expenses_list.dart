import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_utils.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../domain/entities/expense_entity.dart';

class RecentExpensesList extends StatelessWidget {
  final List<ExpenseEntity> expenses;

  const RecentExpensesList({super.key, required this.expenses});

  @override
  Widget build(BuildContext context) {
    return Column(
      children:
          expenses.map((expense) => _ExpenseTile(expense: expense)).toList(),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  final ExpenseEntity expense;

  const _ExpenseTile({required this.expense});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categoryColor = AppColors.getCategoryColor(expense.categoryId);

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.itemGap),
      child: ListTile(
        onTap: () => context.push('/expense/${expense.id}'),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: categoryColor.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            _getCategoryIcon(expense.categoryId),
            color: categoryColor,
          ),
        ),
        title: Text(
          expense.description,
          style: AppTypography.titleMedium,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          AppDateUtils.formatDate(expense.expenseDate),
          style: AppTypography.bodySmall.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
        trailing: Text(
          CurrencyUtils.formatAmount(expense.amount, expense.currency),
          style: AppTypography.titleMedium.copyWith(
            color: theme.colorScheme.error,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return Icons.restaurant;
      case 'groceries':
        return Icons.shopping_basket;
      case 'transportation':
        return Icons.directions_car;
      case 'fuel':
        return Icons.local_gas_station;
      case 'medical':
        return Icons.local_hospital;
      case 'utilities':
        return Icons.bolt;
      case 'shopping':
        return Icons.shopping_bag;
      case 'entertainment':
        return Icons.movie;
      case 'education':
        return Icons.school;
      case 'family':
        return Icons.family_restroom;
      default:
        return Icons.more_horiz;
    }
  }
}
