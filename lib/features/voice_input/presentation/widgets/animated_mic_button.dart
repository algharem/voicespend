import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AnimatedMicButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool isListening;

  const AnimatedMicButton({
    super.key,
    required this.onTap,
    required this.isListening,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color:
              isListening ? theme.colorScheme.error : theme.colorScheme.primary,
          boxShadow: [
            BoxShadow(
              color: (isListening
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary)
                  .withOpacity(0.3),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Icon(
          isListening ? Icons.stop : Icons.mic,
          size: 36,
          color: Colors.white,
        ),
      )
          .animate(
            target: isListening ? 1 : 0,
            onPlay: (controller) => controller.repeat(),
          )
          .scale(
            begin: const Offset(1, 1),
            end: const Offset(1.1, 1.1),
            duration: 1000.ms,
            curve: Curves.easeInOut,
          ),
    );
  }
}
