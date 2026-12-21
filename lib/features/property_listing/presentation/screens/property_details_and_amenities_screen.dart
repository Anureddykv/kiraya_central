import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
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
        final furnishingList = controller.furnishingOptions;
        final amenitiesList = controller.availableAmenities;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!draft.isPlot) ...[
              Text('Furnishing', style: AppTextStyles.medium14),
              const SizedBox(height: 8),
              Row(
                spacing: 8,
                children: [
                  for (final f in PropertyDraft.furnishingOptions.keys)
                    Expanded(
                      child: SelectChip(
                        label: f,
                        selected: draft.furnishing == f,
                        onTap: () =>
                            controller.edit((d) => d.copyWith(furnishing: f)),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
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
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final a in controller.amenities)
                  SelectChip(
                    label: a.name,
                    isPill: true,
                    selected: draft.amenityIds.contains(a.id),
                    onTap: () => controller.toggleAmenity(a.id),
                  ),
              ],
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
