import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class MicButton extends StatelessWidget {
  final bool isListening;
  final VoidCallback onTap;

  const MicButton({
    super.key,
    required this.isListening,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: isListening ? 140 : 120,
        height: isListening ? 140 : 120,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isListening
              ? Theme.of(context).colorScheme.error.withOpacity(0.1)
              : Theme.of(context).colorScheme.primaryContainer,
          boxShadow: [
            BoxShadow(
              color: (isListening
                      ? Colors.red
                      : Theme.of(context).colorScheme.primary)
                  .withOpacity(0.3),
              blurRadius: isListening ? 40 : 20,
              spreadRadius: isListening ? 10 : 5,
            ),
          ],
        ),
        child: Center(
          child: Icon(
            isListening ? Icons.stop : Icons.mic,
            size: isListening ? 56 : 48,
            color: isListening
                ? Theme.of(context).colorScheme.error
                : Theme.of(context).colorScheme.primary,
          )
              .animate(
                target: isListening ? 1 : 0,
                onComplete: (controller) => controller.repeat(),
              )
              .scaleXY(
                begin: 1,
                end: 1.2,
                duration: 800.ms,
                curve: Curves.easeInOut,
              ),
        ),
      ),
    );
  }
}
