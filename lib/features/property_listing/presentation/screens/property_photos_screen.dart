import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/features/property_listing/presentation/widgets/listing_wizard_scaffold.dart';

class PropertyPhotosScreen extends StatelessWidget {
  const PropertyPhotosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListingWizardScaffold(
      step: 5,
      stepLabel: 'Photos',
      title: 'Photos',
      onContinue: () => context.push(RoutePaths.listingReview),
      child: GestureDetector(
        onTap: () {},
        child: Container(
          height: 172,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.upload, size: 28, color: AppColors.ink),
              const SizedBox(height: 12),
              Text('Tap to upload photos', style: AppTextStyles.body14),
              const SizedBox(height: 12),
              Text('At least 1 required', style: AppTextStyles.caption),
            ],
          ),
        ),
      ),
    );
  }
}
