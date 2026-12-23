import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/features/property_listing/presentation/controllers/property_listing_controller.dart';
import 'package:kiraya_central/features/property_listing/presentation/widgets/listing_wizard_scaffold.dart';
import 'package:kiraya_central/shared/widgets/app_text_field.dart';

class ReviewAndPublishScreen extends StatelessWidget {
  const ReviewAndPublishScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = findOrPutController(() => PropertyListingController());
    final profile = findOrPutController(() => ProfileController());
    final isEdit = controller.editing.value != null;
    return ListingWizardScaffold(
      step: 6,
      stepLabel: 'Review',
      title: isEdit ? 'Review & save' : 'Review & publish',
      continueLabel: isEdit ? 'Save changes' : 'Publish listing',
      onContinue: () async {
        if (isEdit) return ListingWizardScaffold.saveEdits(context);
        if (await controller.publishListing() && context.mounted) {
          context.go(RoutePaths.listingSubmitted);
        }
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
                  _Row('Title', draft.title.trim()),
                  _Row('Type', draft.listingType),
                  _Row('Property', draft.propertyType),
                  if (!draft.isPlot) _Row('BHK', draft.bhk),
                  _Row('Address', draft.address.trim()),
                  _Row('City', draft.city.trim()),
                  _Row(
                    'Price',
                    '₹${draft.price.trim()}${draft.isRent ? ' a month' : ''}',
                  ),
                  _Row('Area', '${draft.area.trim()} ${draft.areaUnit}'),
                  _Row(
                    'Photos',
                    '${draft.savedPhotos.length + draft.photos.length}',
                  ),
                  if (draft.savedVideos.isNotEmpty || draft.videos.isNotEmpty)
                    _Row(
                      'Videos',
                      '${draft.savedVideos.length + draft.videos.length}',
                    ),
                ],
              ),
            ),
            // An edit costs nothing.
            if (!isEdit) ...[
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
                      profile.quota.value?.summary ??
                          'We will tell you before you pay anything.',
                      style: AppTextStyles.caption.copyWith(
                        color: const Color(0xCCFFFFFF),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            AppTextField(
              label: 'Your name',
              hint: 'Full name',
              key: ValueKey('name-${controller.filledIn.value}'),
              initialValue: draft.contactName,
              onChanged: (v) =>
                  controller.edit((d) => d.copyWith(contactName: v)),
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Phone',
              hint: '10-digit mobile number',
              key: ValueKey('phone-${controller.filledIn.value}'),
              initialValue: draft.contactPhone,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (v) =>
                  controller.edit((d) => d.copyWith(contactPhone: v)),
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
          Text(label, style: AppTextStyles.muted14),
          const SizedBox(width: 24),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.medium14,
            ),
          ),
        ],
      ),
    );
  }
}
