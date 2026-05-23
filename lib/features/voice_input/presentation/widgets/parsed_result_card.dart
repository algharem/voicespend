import 'package:flutter/material.dart';
import 'package:voicespend/core/constants/app_constants.dart';
import '../../../../core/services/nlp_parser_service.dart';
import '../../../../core/theme/color_palette.dart';

class ParsedResultCard extends StatelessWidget {
  final ParsedExpense parsedExpense;
  final VoidCallback onSave;
  final VoidCallback onEdit;

  const ParsedResultCard({
    super.key,
    required this.parsedExpense,
    required this.onSave,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.auto_awesome,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Parsed Result',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const Spacer(),
              if (!parsedExpense.isComplete)
                Chip(
                  label: const Text('Incomplete'),
                  backgroundColor: Colors.orange.shade100,
                  labelStyle:
                      TextStyle(color: Colors.orange.shade800, fontSize: 12),
                  padding: EdgeInsets.zero,
                ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoRow('Amount', _formatAmount()),
          _buildInfoRow('Category', parsedExpense.category ?? 'Not detected'),
          _buildInfoRow(
              'Description', parsedExpense.description ?? 'Not detected'),
          _buildInfoRow('Date', _formatDate()),
          if (parsedExpense.merchant != null)
            _buildInfoRow('Merchant', parsedExpense.merchant!),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text('Edit'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: parsedExpense.isComplete ? onSave : null,
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Save'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatAmount() {
    if (parsedExpense.amount == null) return 'Not detected';
    final symbol = AppConstants.currencySymbols[parsedExpense.currency] ?? '\$';
    return '$symbol${parsedExpense.amount!.toStringAsFixed(2)} ${parsedExpense.currency ?? ''}';
  }

  String _formatDate() {
    if (parsedExpense.date == null) return 'Today';
    final now = DateTime.now();
    final date = parsedExpense.date!;
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return 'Today';
    }
    return '${date.day}/${date.month}/${date.year}';
  }
}
