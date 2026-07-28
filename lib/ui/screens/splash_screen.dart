import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:lottie/lottie.dart';
import '../../core/app_colors.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToLogin();
  }

  _navigateToLogin() async {
    await Future.delayed(const Duration(seconds: 3));
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset(
              'assets/animations/splash_animation.json',
              width: 200,
              height: 200,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.auto_stories,
                  size: 100,
                  color: Colors.white,
                ).animate().fade(duration: 800.ms).scale(delay: 200.ms);
              },
            ),
            const SizedBox(height: 20),
            Text(
              'StudyFlow',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
            ).animate().slideY(begin: 0.3, end: 0, duration: 800.ms).fade(),
            const SizedBox(height: 10),
            Text(
              'slogan'.tr(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withOpacity(0.8),
                  ),
            ).animate().fade(delay: 500.ms),
            const SizedBox(height: 60),
            // Smooth Loading Indicator with Pulse and Shimmer
            Container(
              padding: const EdgeInsets.all(4),
              child: const CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white70),
              ),
            )
                .animate(onPlay: (controller) => controller.repeat())
                .shimmer(duration: 1200.ms, color: Colors.white24)
                .animate() // reset for entrance animation
                .fade(delay: 800.ms, duration: 600.ms)
                .scale(delay: 800.ms, begin: const Offset(0.8, 0.8), end: const Offset(1, 1), curve: Curves.easeOutBack),
          ],
        ),
      ),
    );
  }
}
