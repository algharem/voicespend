import 'package:flutter/material.dart';

class ConfidenceIndicator extends StatelessWidget {
  final double confidence;

  const ConfidenceIndicator({super.key, required this.confidence});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          confidence >= 0.8
              ? Icons.signal_cellular_alt
              : confidence >= 0.5
                  ? Icons.signal_cellular_alt_2_bar
                  : Icons.signal_cellular_alt_1_bar,
          size: 16,
          color: confidence >= 0.8
              ? Colors.green
              : confidence >= 0.5
                  ? Colors.orange
                  : Colors.red,
        ),
        const SizedBox(width: 4),
        Text(
          '${(confidence * 100).toStringAsFixed(0)}%',
          style: TextStyle(
            fontSize: 12,
            color: confidence >= 0.8
                ? Colors.green
                : confidence >= 0.5
                    ? Colors.orange
                    : Colors.red,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
