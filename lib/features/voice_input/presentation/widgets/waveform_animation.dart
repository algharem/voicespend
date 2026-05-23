import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class WaveformAnimation extends StatelessWidget {
  const WaveformAnimation({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 6,
          height: 40,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
            borderRadius: BorderRadius.circular(3),
          ),
        )
            .animate(
              onComplete: (controller) => controller.repeat(reverse: true),
            )
            .scaleY(
              begin: 0.3,
              end: 1.0,
              duration: Duration(milliseconds: 400 + (index * 100)),
              curve: Curves.easeInOut,
            );
      }),
    );
  }
}
