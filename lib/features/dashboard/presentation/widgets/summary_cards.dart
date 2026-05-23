import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:voicespend/features/settings/presentation/providers/settings_provider.dart';
// import '../../providers/dashboard_provider.dart';
import '../../../../core/utils/currency_utils.dart';

class SummaryCards extends ConsumerWidget {
  final double todayTotal;
  final double weeklyTotal;
  final double monthlyTotal;

  const SummaryCards({
    super.key,
    required this.todayTotal,
    required this.weeklyTotal,
    required this.monthlyTotal,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            title: 'Today',
            amount: todayTotal,
            icon: Icons.today,
            color: Theme.of(context).colorScheme.primary,
            currency: ref.watch(settingsProvider).value?.currency ?? 'USD',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryCard(
            title: 'This Week',
            amount: weeklyTotal,
            icon: Icons.calendar_view_week,
            color: Theme.of(context).colorScheme.secondary,
            currency: ref.watch(settingsProvider).value?.currency ?? 'USD',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryCard(
            title: 'This Month',
            amount: monthlyTotal,
            icon: Icons.calendar_month,
            color: Theme.of(context).colorScheme.tertiary,
            currency: ref.watch(settingsProvider).value?.currency ?? 'USD',
          ),
        ),
      ],
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2);
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final double amount;
  final IconData icon;
  final Color color;
  final String currency;

  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              color: color.withOpacity(0.8),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${CurrencyUtils.getSymbol(currency)}${amount.toStringAsFixed(0)}',
              style: TextStyle(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
