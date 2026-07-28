import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/app_colors.dart';
import '../../core/settings_service.dart';

class RateAppScreen extends StatefulWidget {
  const RateAppScreen({super.key});

  @override
  State<RateAppScreen> createState() => _RateAppScreenState();
}

class _RateAppScreenState extends State<RateAppScreen> {
  int _selectedRating = 0;
  final TextEditingController _feedbackController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('rate_app'.tr()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Icon(
              Icons.stars_rounded,
              size: 100,
              color: AppColors.warning,
            ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
            const SizedBox(height: 24),
            Text(
              'Bagaimana pengalaman Anda?',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'Rating Anda sangat berarti bagi kami untuk terus mengembangkan StudyFlow.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  onPressed: () {
                    setState(() {
                      _selectedRating = index + 1;
                    });
                  },
                  icon: Icon(
                    index < _selectedRating ? Icons.star_rounded : Icons.star_outline_rounded,
                    size: 48,
                    color: AppColors.warning,
                  ),
                );
              }),
            ),
            const SizedBox(height: 40),
            if (_selectedRating > 0) ...[
              TextField(
                controller: _feedbackController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Tuliskan saran atau masukan Anda (Opsional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ).animate().fade().slideY(begin: 0.1, end: 0),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  // Jika rating 4 atau 5, arahkan ke Store asli
                  if (_selectedRating >= 4) {
                    SettingsService.instance.rateApp();
                    Navigator.pop(context);
                  } else {
                    // Jika rating rendah, cukup tampilkan pesan terima kasih
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Terima kasih atas masukan Anda!')),
                    );
                    Navigator.pop(context);
                  }
                },
                child: const Text('Kirim Rating'),
              ).animate().fade(delay: 200.ms),
            ],
          ],
        ),
      ),
    );
  }
}
