import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/core/constants/app_assets.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';
import 'package:kiraya_central/features/onboarding/presentation/widgets/onboarding_page_view.dart';

class QuickListingScreen extends StatelessWidget {
  const QuickListingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return OnboardingLayout(
      image: AppAssets.maredpally,
      title: AppStrings.listInMinutes,
      body: AppStrings.listInMinutesDesc,
      cta: AppStrings.getStarted,
      index: 2,
      onNext: () => context.go(RoutePaths.login),
    );
  }
}
