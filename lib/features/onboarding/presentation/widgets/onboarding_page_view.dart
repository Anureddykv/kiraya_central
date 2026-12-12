import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/features/onboarding/presentation/widgets/onboarding_indicator.dart';
import 'package:kiraya_central/shared/widgets/app_button.dart';

class OnboardingLayout extends StatelessWidget {
  const OnboardingLayout({
    super.key,
    required this.image,
    required this.title,
    required this.body,
    required this.cta,
    required this.index,
    required this.onNext,
  });

  final String image;
  final String title;
  final String body;
  final String cta;
  final int index;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(image, fit: BoxFit.cover),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xF2F5F6F8)],
                      stops: [0.45, 1],
                    ),
                  ),
                ),
                SafeArea(
                  child: Align(
                    alignment: Alignment.topRight,
                    child: TextButton(
                      onPressed: () => context.go(RoutePaths.login),
                      child: Text('Skip', style: AppTextStyles.muted14),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                OnboardingIndicator(index: index),
                const SizedBox(height: 24),
                Text(title, style: AppTextStyles.h1),
                const SizedBox(height: 8),
                Text(body, style: AppTextStyles.body),
                const SizedBox(height: 32),
                AppButton(label: cta, onPressed: onNext),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
