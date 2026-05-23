import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class VoiceWaveform extends StatelessWidget {
  final bool isActive;

  const VoiceWaveform({
    super.key,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(7, (index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: 5,
          height: 30,
          decoration: BoxDecoration(
            color: isActive
                ? Theme.of(context).colorScheme.primary
                : Colors.grey.shade300,
            borderRadius: BorderRadius.circular(3),
          ),
        )
            .animate(
              onComplete: (controller) => controller.repeat(reverse: true),
            )
            .scaleY(
              begin: 0.3,
              end: 1.0,
              duration: Duration(milliseconds: 500 + (index * 80)),
              curve: Curves.easeInOut,
            );
      }),
    );
  }
}
// import 'package:flutter/material.dart';
// import 'package:flutter_animate/flutter_animate.dart';

// class VoiceWaveform extends StatelessWidget {
//   final bool isActive;

//   const VoiceWaveform({
//     super.key,
//     required this.isActive,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: List.generate(7, (index) {
//         return Container(
//           margin: const EdgeInsets.symmetric(horizontal: 3),
//           width: 5,
//           height: 30,
//           decoration: BoxDecoration(
//             color: isActive
//                 ? Theme.of(context).colorScheme.primary
//                 : Colors.grey.shade300,
//             borderRadius: BorderRadius.circular(3),
//           ),
//         )
//             .animate(
//               onComplete: (controller) => controller.repeat(reverse: true),
//             )
//             .scaleY(
//               begin: 0.3,
//               end: 1.0,
//               duration: Duration(milliseconds: 500 + (index * 80)),
//               curve: Curves.easeInOut,
//             );
//       }),
//     );
//   }
// }
// // import 'package:flutter/material.dart';
// // import 'package:flutter_animate/flutter_animate.dart';

// // class VoiceWaveform extends StatelessWidget {
// //   const VoiceWaveform({super.key});

// //   @override
// //   Widget build(BuildContext context) {
// //     final theme = Theme.of(context);

// //     return Row(
// //       mainAxisAlignment: MainAxisAlignment.center,
// //       children: List.generate(5, (index) {
// //         return Container(
// //           width: 6,
// //           height: 20,
// //           margin: const EdgeInsets.symmetric(horizontal: 3),
// //           decoration: BoxDecoration(
// //             color: theme.colorScheme.primary,
// //             borderRadius: BorderRadius.circular(3),
// //           ),
// //         )
// //             .animate(
// //               onPlay: (controller) => controller.repeat(reverse: true),
// //             )
// //             .scaleY(
// //               begin: 0.5,
// //               end: 1.5,
// //               duration: (600 + index * 100).ms,
// //               curve: Curves.easeInOut,
// //             );
// //       }),
// //     );
// //   }
// // }
