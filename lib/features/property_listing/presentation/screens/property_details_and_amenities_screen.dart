import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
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
        controller.setStep(5);
        context.push(RoutePaths.listingPhotos);
      },
      child: Obx(() {
        final draft = controller.draft.value;
        final furnishingList = controller.furnishingOptions;
        final amenitiesList = controller.availableAmenities;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Furnishing', style: AppTextStyles.medium14),
            const SizedBox(height: 8),
            Row(
              children: [
                for (int i = 0; i < furnishingList.length; i++) ...[
                  Expanded(
                    child: SelectChip(
                      label: furnishingList[i],
                      selected: draft.furnishing == furnishingList[i],
                      onTap: () => controller.setFurnishing(furnishingList[i]),
                    ),
                  ),
                  if (i < furnishingList.length - 1) const SizedBox(width: 8),
                ],
              ],
            ),
            const SizedBox(height: 20),
            AppTextField(
              label: 'Description',
              hint: "Describe the property, neighbourhood, what's nearby",
              initialValue: draft.description,
              maxLines: 4,
              onChanged: controller.setDescription,
            ),
            const SizedBox(height: 20),
            Text('Amenities', style: AppTextStyles.medium14),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final a in amenitiesList)
                  SelectChip(
                    label: a,
                    isPill: true,
                    selected: draft.amenities.contains(a),
                    onTap: () => controller.toggleAmenity(a),
                  ),
              ],
            ),
          ],
        );
      }),
    );
  }
}
