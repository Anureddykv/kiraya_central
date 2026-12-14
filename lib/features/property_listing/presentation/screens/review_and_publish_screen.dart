import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/property_listing/presentation/controllers/property_listing_controller.dart';
import 'package:kiraya_central/features/property_listing/presentation/widgets/listing_wizard_scaffold.dart';
import 'package:kiraya_central/shared/widgets/app_text_field.dart';

class ReviewAndPublishScreen extends StatelessWidget {
  const ReviewAndPublishScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = findOrPutController(() => PropertyListingController());
    return ListingWizardScaffold(
      step: 6,
      stepLabel: 'Review',
      title: 'Review & publish',
      continueLabel: 'Publish listing',
      onContinue: () {
        controller.publishListing();
        context.go(RoutePaths.listingSubmitted);
      },
      child: Obx(() {
        final draft = controller.draft.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.photoFallback,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Column(
                children: [
                  _Row('Type', draft.listingType),
                  _Row(
                    'Property',
                    draft.propertyType.isEmpty ? '—' : draft.propertyType,
                  ),
                  _Row('BHK', draft.bhk.isEmpty ? '—' : draft.bhk),
                  _Row('City', draft.city),
                  _Row(
                    'Locality',
                    draft.locality.trim().isEmpty ? '—' : draft.locality.trim(),
                  ),
                  _Row('Price', draft.formattedPrice),
                  _Row('Photos', '${draft.photos.length}'),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.ink,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pricing',
                    style: AppTextStyles.medium14.copyWith(
                      color: AppColors.surface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'First listing free · Additional listings ₹250 each',
                    style: AppTextStyles.caption.copyWith(
                      color: const Color(0xCCFFFFFF),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            AppTextField(
              label: 'Your name',
              hint: 'Full name',
              initialValue: draft.contactName,
              onChanged: controller.setContactName,
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Phone',
              hint: '+91 98765 43210',
              initialValue: draft.contactPhone,
              onChanged: controller.setContactPhone,
            ),
          ],
        );
      }),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTextStyles.muted14)),
          Text(value, style: AppTextStyles.medium14),
        ],
      ),
    );
  }
}
