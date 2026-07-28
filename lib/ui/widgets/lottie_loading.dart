import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_animate/flutter_animate.dart';

class LottieLoading extends StatelessWidget {
  final double size;
  const LottieLoading({super.key, this.size = 200});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Lottie.asset(
        'assets/animations/loading.json',
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          // Fallback jika file lottie belum ada
          return const CircularProgressIndicator(
            strokeWidth: 3,
          ).animate(onPlay: (controller) => controller.repeat())
           .shimmer(duration: 1200.ms);
        },
      ),
    ).animate().fade(duration: 400.ms).scale(begin: const Offset(0.9, 0.9));
  }
}
