import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_utils.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_indicator.dart';
import '../providers/analytics_provider.dart';
import '../widgets/spending_chart.dart';
import '../widgets/category_breakdown.dart';

class AnalyticsPage extends ConsumerWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(analyticsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
      ),
      body: analyticsAsync.when(
        data: (data) => _buildAnalytics(context, data, theme),
        loading: () =>
            const LoadingIndicator(message: 'Analyzing your spending...'),
        error: (error, _) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(analyticsProvider),
        ),
      ),
    );
  }

  Widget _buildAnalytics(
      BuildContext context, AnalyticsData data, ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Overview', style: AppTypography.headingMedium),
          const SizedBox(height: AppSpacing.itemGap),
          _buildOverviewCards(data, theme),
          const SizedBox(height: AppSpacing.sectionGap),
          Text('Spending Trend', style: AppTypography.headingMedium),
          const SizedBox(height: AppSpacing.itemGap),
          SpendingChart(dailySpending: data.dailySpending),
          const SizedBox(height: AppSpacing.sectionGap),
          Text('Category Breakdown', style: AppTypography.headingMedium),
          const SizedBox(height: AppSpacing.itemGap),
          CategoryBreakdown(
            categoryData: data.categoryBreakdown,
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCards(AnalyticsData data, ThemeData theme) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _OverviewCard(
                title: 'This Month',
                value: CurrencyUtils.formatCompact(data.totalMonthly, 'YER'),
                icon: Icons.calendar_month,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.itemGap),
            Expanded(
              child: _OverviewCard(
                title: 'This Week',
                value: CurrencyUtils.formatCompact(data.totalWeekly, 'YER'),
                icon: Icons.calendar_view_week,
                color: theme.colorScheme.secondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.itemGap),
        Row(
          children: [
            Expanded(
              child: _OverviewCard(
                title: 'Transactions',
                value: data.transactionCount.toString(),
                icon: Icons.receipt_long,
                color: theme.colorScheme.tertiary,
              ),
            ),
            const SizedBox(width: AppSpacing.itemGap),
            Expanded(
              child: _OverviewCard(
                title: 'Daily Avg',
                value: CurrencyUtils.formatCompact(data.averageDaily, 'YER'),
                icon: Icons.trending_up,
                color: Colors.orange,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _OverviewCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _OverviewCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: AppTypography.headingSmall.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: AppTypography.bodySmall.copyWith(
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
