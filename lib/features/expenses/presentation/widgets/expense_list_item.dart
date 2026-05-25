import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:voicespend/features/settings/presentation/providers/settings_provider.dart';
import '../../../../domain/entities/expense_entity.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../features/dashboard/presentation/providers/dashboard_provider.dart';
import '../../../../core/utils/currency_utils.dart';

class ExpenseListItem extends ConsumerWidget {
  final ExpenseEntity expense;
  final VoidCallback? onDelete;

  const ExpenseListItem({
    super.key,
    required this.expense,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(settingsProvider).value?.currency ?? 'USD';
    return Slidable(
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => onDelete?.call(),
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            icon: Icons.delete_outline,
            borderRadius: BorderRadius.circular(12),
            label: 'Delete',
          ),
        ],
      ),
      child: InkWell(
        onTap: () => context.push('/expense/${expense.id}'),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.getCategoryColor(expense.categoryId)
                      .withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getCategoryIcon(expense.categoryId),
                  color: AppColors.getCategoryColor(expense.categoryId),
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense.categoryId,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      expense.description,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '-${CurrencyUtils.getSymbol(currency)}${expense.amount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatDate(expense.expenseDate),
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return Icons.restaurant_rounded;
      case 'groceries':
        return Icons.shopping_basket_rounded;
      case 'transportation':
        return Icons.directions_car_rounded;
      case 'fuel':
        return Icons.local_gas_station_rounded;
      case 'medical':
        return Icons.local_hospital_rounded;
      case 'utilities':
        return Icons.bolt_rounded;
      case 'shopping':
        return Icons.shopping_bag_rounded;
      case 'entertainment':
        return Icons.movie_rounded;
      case 'education':
        return Icons.school_rounded;
      case 'family':
        return Icons.family_restroom_rounded;
      default:
        return Icons.more_horiz_rounded;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return 'Today';
    } else if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day - 1) {
      return 'Yesterday';
    }
    return '${date.day}/${date.month}';
  }
}
// import 'package:flutter/material.dart';
// import 'package:flutter_slidable/flutter_slidable.dart';
// import 'package:go_router/go_router.dart';
// import '../../../../core/theme/app_colors.dart';
// import '../../../../core/theme/app_spacing.dart';
// import '../../../../core/theme/app_typography.dart';
// import '../../../../core/utils/currency_utils.dart';
// import '../../../../core/utils/date_utils.dart';
// import '../../../../domain/entities/expense_entity.dart';

// class ExpenseListItem extends StatelessWidget {
//   final ExpenseEntity expense;
//   final VoidCallback onDelete;

//   const ExpenseListItem({
//     super.key,
//     required this.expense,
//     required this.onDelete,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final categoryColor = AppColors.getCategoryColor(expense.categoryId);

//     return Slidable(
//       endActionPane: ActionPane(
//         motion: const ScrollMotion(),
//         children: [
//           SlidableAction(
//             onPressed: (_) => onDelete(),
//             backgroundColor: Colors.red,
//             foregroundColor: Colors.white,
//             icon: Icons.delete,
//             label: 'Delete',
//             borderRadius: BorderRadius.circular(12),
//           ),
//         ],
//       ),
//       child: Card(
//         margin: const EdgeInsets.only(bottom: AppSpacing.itemGap),
//         child: ListTile(
//           onTap: () => context.push('/expense/${expense.id}'),
//           leading: Container(
//             width: 48,
//             height: 48,
//             decoration: BoxDecoration(
//               color: categoryColor.withOpacity(0.2),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Icon(
//               _getCategoryIcon(expense.categoryId),
//               color: categoryColor,
//             ),
//           ),
//           title: Text(
//             expense.description,
//             style: AppTypography.titleMedium,
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//           ),
//           subtitle: Text(
//             AppDateUtils.formatDisplay(expense.expenseDate),
//             style: AppTypography.bodySmall.copyWith(
//               color: theme.colorScheme.onSurface.withOpacity(0.6),
//             ),
//           ),
//           trailing: Text(
//             CurrencyUtils.formatAmount(expense.amount, expense.currency),
//             style: AppTypography.titleMedium.copyWith(
//               color: theme.colorScheme.error,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   IconData _getCategoryIcon(String category) {
//     switch (category.toLowerCase()) {
//       case 'food':
//         return Icons.restaurant;
//       case 'groceries':
//         return Icons.shopping_basket;
//       case 'transportation':
//         return Icons.directions_car;
//       case 'fuel':
//         return Icons.local_gas_station;
//       case 'medical':
//         return Icons.local_hospital;
//       case 'utilities':
//         return Icons.bolt;
//       case 'shopping':
//         return Icons.shopping_bag;
//       case 'entertainment':
//         return Icons.movie;
//       case 'education':
//         return Icons.school;
//       case 'family':
//         return Icons.family_restroom;
//       default:
//         return Icons.more_horiz;
//     }
//   }
// }
