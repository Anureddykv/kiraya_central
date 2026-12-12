import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/core/constants/app_assets.dart';
import 'package:kiraya_central/features/onboarding/presentation/widgets/onboarding_page_view.dart';

class VerifiedHomesScreen extends StatelessWidget {
  const VerifiedHomesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return OnboardingLayout(
      image: AppAssets.kondapur,
      title: 'Verified homes',
      body:
          'Every listing reviewed and checked before it goes live. No junk, no ghosts.',
      cta: 'Next',
      index: 0,
      onNext: () => context.go(RoutePaths.directCommunication),
    );
  }
}
