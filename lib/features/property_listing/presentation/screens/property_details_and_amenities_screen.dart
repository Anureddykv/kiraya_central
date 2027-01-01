import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/property_listing/domain/entities/property_draft.dart';
import 'package:kiraya_central/features/property_listing/presentation/controllers/property_listing_controller.dart';
import 'package:kiraya_central/features/property_listing/presentation/widgets/listing_wizard_scaffold.dart';
import 'package:kiraya_central/shared/widgets/app_text_field.dart';

class PropertyDetailsAndAmenitiesScreen extends StatelessWidget {
  const PropertyDetailsAndAmenitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = findOrPutController(() => PropertyListingController());
    return ListingWizardScaffold(
      step: 4,
      stepLabel: 'Details',
      title: 'Details & amenities',
      onContinue: () {
        if (controller.finishStep(4)) context.push(RoutePaths.listingPhotos);
      },
      child: Obx(() {
        final draft = controller.draft.value;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!draft.isPlot) ...[
              Text('Furnishing', style: AppTextStyles.medium14),
              const SizedBox(height: 4),
              for (final f in PropertyDraft.furnishingOptions.keys)
                InkWell(
                  onTap: () => controller.edit((d) => d.copyWith(furnishing: f)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: Radio<String>(
                            value: f,
                            groupValue: draft.furnishing,
                            activeColor: AppColors.ink,
                            onChanged: (v) {
                              if (v != null) {
                                controller.edit((d) => d.copyWith(furnishing: v));
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(f, style: AppTextStyles.body14),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),
            ],
            AppTextField(
              key: ValueKey('description-${controller.filledIn.value}'),
              label: 'Description',
              hint: "Describe the property, neighbourhood, what's nearby",
              initialValue: draft.description,
              maxLines: 4,
              onChanged: (v) =>
                  controller.edit((d) => d.copyWith(description: v)),
            ),
            const SizedBox(height: 20),
            Text('Amenities', style: AppTextStyles.medium14),
            const SizedBox(height: 4),
            for (final a in controller.amenities)
              InkWell(
                onTap: () => controller.toggleAmenity(a.id),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: Checkbox(
                          value: draft.amenityIds.contains(a.id),
                          activeColor: AppColors.ink,
                          onChanged: (_) => controller.toggleAmenity(a.id),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(a.name, style: AppTextStyles.body14)),
                    ],
                  ),
                ),
              ),
            if (controller.choicesFailed.value)
              TextButton(
                onPressed: controller.loadChoices,
                child: const Text('Could not load the amenities. Tap to try again.'),
              ),
          ],
        );
      }),
    );
  }
}
