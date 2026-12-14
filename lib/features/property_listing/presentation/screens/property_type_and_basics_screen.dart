import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/property_listing/presentation/controllers/property_listing_controller.dart';
import 'package:kiraya_central/features/property_listing/presentation/widgets/listing_wizard_scaffold.dart';

class PropertyTypeAndBasicsScreen extends StatelessWidget {
  const PropertyTypeAndBasicsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = findOrPutController(() => PropertyListingController());
    return ListingWizardScaffold(
      step: 1,
      stepLabel: 'Type & basics',
      title: 'Type & basics',
      onContinue: () {
        controller.setStep(2);
        context.push(RoutePaths.listingLocation);
      },
      child: Obx(() {
        final draft = controller.draft.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Listing type', style: AppTextStyles.medium14),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: SelectChip(
                    label: 'For rent',
                    selected: draft.listingType == 'For rent',
                    onTap: () => controller.setListingType('For rent'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SelectChip(
                    label: 'For sale',
                    selected: draft.listingType == 'For sale',
                    onTap: () => controller.setListingType('For sale'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Property type', style: AppTextStyles.medium14),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in [
                  'Apartment',
                  'Villa',
                  'Penthouse',
                  'House',
                  'Plot',
                ])
                  SelectChip(
                    label: t,
                    isPill: true,
                    selected: draft.propertyType == t,
                    onTap: () => controller.setPropertyType(t),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text('BHK', style: AppTextStyles.medium14),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final n in ['1', '2', '3', '4', '5+']) ...[
                  Expanded(
                    child: SelectChip(
                      label: n,
                      selected: draft.bhk == n,
                      onTap: () => controller.setBhk(n),
                    ),
                  ),
                  if (n != '5+') const SizedBox(width: 8),
                ],
              ],
            ),
          ],
        );
      }),
    );
  }
}
