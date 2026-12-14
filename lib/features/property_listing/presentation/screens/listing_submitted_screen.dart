import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/property_listing/presentation/controllers/property_listing_controller.dart';
import 'package:kiraya_central/shared/widgets/app_button.dart';

class ListingSubmittedScreen extends StatelessWidget {
  const ListingSubmittedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = findOrPutController(() => PropertyListingController());
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: AppColors.photoFallback,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, size: 28, color: AppColors.ink),
              ),
              const SizedBox(height: 16),
              Text('Listing submitted', style: AppTextStyles.h2),
              const SizedBox(height: 8),
              Text(
                "Under review. We'll notify you once it's live.",
                textAlign: TextAlign.center,
                style: AppTextStyles.muted14,
              ),
              const SizedBox(height: 24),
              AppButton(
                label: 'Done',
                onPressed: () {
                  controller.resetDraft();
                  context.go(RoutePaths.home);
                },
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
