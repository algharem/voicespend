import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_indicator.dart';
import '../providers/expense_provider.dart';
import '../widgets/expense_list_item.dart';

class ExpenseListPage extends ConsumerStatefulWidget {
  const ExpenseListPage({super.key});

  @override
  ConsumerState<ExpenseListPage> createState() => _ExpenseListPageState();
}

class _ExpenseListPageState extends ConsumerState<ExpenseListPage> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final expensesAsync = _searchQuery.isEmpty
        ? ref.watch(allExpensesProvider)
        : ref.watch(searchExpensesProvider(_searchQuery));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            child: SearchBar(
              hintText: 'Search expenses...',
              onChanged: (value) => setState(() => _searchQuery = value),
              leading: const Icon(Icons.search),
              trailing: _searchQuery.isNotEmpty
                  ? [
                      IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() => _searchQuery = ''),
                      ),
                    ]
                  : null,
            ),
          ),
        ),
      ),
      body: expensesAsync.when(
        data: (expenses) {
          if (expenses.isEmpty) {
            return EmptyState(
              icon: Icons.receipt_long,
              title:
                  _searchQuery.isEmpty ? 'No expenses yet' : 'No results found',
              subtitle: _searchQuery.isEmpty
                  ? 'Add your first expense using voice'
                  : 'Try a different search term',
              action: _searchQuery.isEmpty
                  ? FilledButton.icon(
                      onPressed: () => context.push('/voice-input'),
                      icon: const Icon(Icons.mic),
                      label: const Text('Add Expense'),
                    )
                  : null,
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            itemCount: expenses.length,
            itemBuilder: (context, index) {
              final expense = expenses[index];
              return ExpenseListItem(
                expense: expense,
                onDelete: () => _deleteExpense(expense.id),
              );
            },
          );
        },
        loading: () => const LoadingIndicator(),
        error: (error, _) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(allExpensesProvider),
        ),
      ),
    );
  }

  Future<void> _deleteExpense(String id) async {
    final actions = ref.read(expenseActionsProvider);
    await actions.deleteExpense(id);
    ref.invalidate(allExpensesProvider);
  }
}
