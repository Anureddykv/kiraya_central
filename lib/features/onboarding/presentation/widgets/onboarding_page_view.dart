import 'package:material_ui/material_ui.dart';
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
    return GestureDetector(
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity! < 0) {
          // Swipe left -> Next slide
          onNext();
        } else if (details.primaryVelocity! > 0 && index > 0) {
          // Swipe right -> Previous slide
          if (index == 1) context.go(RoutePaths.verifiedHomes);
          if (index == 2) context.go(RoutePaths.directCommunication);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            Container(
              color: AppColors.surface,
              child: SafeArea(
                bottom: false,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    child: TextButton(
                      onPressed: () => context.go(RoutePaths.login),
                      child: Text('Skip', style: AppTextStyles.muted14),
                    ),
                  ),
                ),
              ),
            ),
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
                        colors: [Colors.transparent, Color(0xFFF5F6F8)],
                        stops: [0.48, 1],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OnboardingIndicator(index: index),
                    const SizedBox(height: 16),
                    Text(title, style: AppTextStyles.h1),
                    const SizedBox(height: 8),
                    Text(body, style: AppTextStyles.body),
                    const SizedBox(height: 24),
                    AppButton(label: cta, onPressed: onNext),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
