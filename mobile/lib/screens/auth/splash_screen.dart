import 'package:bimbingan_online/core/theme/app_colors.dart';
import 'package:bimbingan_online/core/theme/app_text.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: AppColors.onNavyFaint, borderRadius: BorderRadius.circular(22)),
              child: const Icon(Icons.school_rounded, size: 44, color: Colors.white),
            ),
            const SizedBox(height: 18),
            Text('Bimbingan Online', style: AppText.title.copyWith(color: Colors.white)),
            const SizedBox(height: 4),
            Text('Belajar lebih terarah', style: AppText.caption.copyWith(color: AppColors.onNavyMuted)),
            const SizedBox(height: 28),
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
