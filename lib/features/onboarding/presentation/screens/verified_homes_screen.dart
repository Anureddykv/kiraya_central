import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/core/constants/app_assets.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';
import 'package:kiraya_central/features/onboarding/presentation/widgets/onboarding_page_view.dart';

class VerifiedHomesScreen extends StatelessWidget {
  const VerifiedHomesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return OnboardingLayout(
      image: AppAssets.premiumKondapur,
      title: AppStrings.verifiedHomes,
      body: AppStrings.verifiedHomesDesc,
      cta: AppStrings.next,
      index: 0,
      onNext: () => context.go(RoutePaths.directCommunication),
    );
  }
}
