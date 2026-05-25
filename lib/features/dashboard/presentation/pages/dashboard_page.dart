import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/summary_cards.dart';
import '../widgets/category_pie_chart.dart';
import '../widgets/recent_transactions.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 120,
            floating: true,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'VoiceSpend',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              centerTitle: true,
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: state.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  Center(child: Text('Error: $error')),
              data: (data) => Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Summary Cards
                    SummaryCards(
                      todayTotal: data.todayTotal,
                      weeklyTotal: data.weeklyTotal,
                      monthlyTotal: data.monthlyTotal,
                    ),

                    const SizedBox(height: 24),

                    // Category Breakdown
                    Text(
                      'Spending by Category',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: CategoryPieChart(
                        categoryData: data.categoryTotals,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Recent Transactions
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recent Transactions',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        TextButton(
                          onPressed: () => context.push('/expenses'),
                          child: const Text('See All'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    RecentTransactions(expenses: data.recentExpenses),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      // floatingActionButton: FloatingActionButton.extended(
      //   onPressed: () => context.push('/voice-input'),
      //   label: const Text('Add Expense'),
      //   icon: const Icon(Icons.mic),
      // ),
      // bottomNavigationBar: NavigationBar(
      //   selectedIndex: _getSelectedIndex(context),
      //   onDestinationSelected: (index) => _onNavigationChanged(context, index),
      //   destinations: const [
      //     NavigationDestination(
      //       icon: Icon(Icons.dashboard),
      //       label: 'Dashboard',
      //     ),
      //     NavigationDestination(
      //       icon: Icon(Icons.receipt_long),
      //       label: 'Expenses',
      //     ),
      //     NavigationDestination(
      //       icon: Icon(Icons.analytics),
      //       label: 'Analytics',
      //     ),
      //     NavigationDestination(
      //       icon: Icon(Icons.people),
      //       label: 'Family',
      //     ),
      //     NavigationDestination(
      //       icon: Icon(Icons.settings),
      //       label: 'Settings',
      //     ),
      //   ],
      // ),
    );
  }

  int _getSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.contains('/analytics')) return 2;
    if (location.contains('/family')) return 3;
    if (location.contains('/settings')) return 4;
    if (location.contains('/expenses')) return 1;
    if (location.contains('/catalogs')) return 5;
    return 0;
  }

  void _onNavigationChanged(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/dashboard');
        break;
      case 1:
        context.go('/expenses');
        break;
      case 2:
        context.go('/analytics');
        break;
      case 3:
        context.go('/family');
        break;
      case 4:
        context.go('/settings');
        break;
      case 5:
        context.go('/catalogs');
        break;
    }
  }
}
