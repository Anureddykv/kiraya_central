import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/property_listing/presentation/controllers/property_listing_controller.dart';
import 'package:kiraya_central/features/property_listing/presentation/widgets/address_field.dart';
import 'package:kiraya_central/features/property_listing/presentation/widgets/listing_wizard_scaffold.dart';
import 'package:kiraya_central/shared/widgets/app_dropdown.dart';
import 'package:kiraya_central/shared/widgets/app_text_field.dart';

class PropertyLocationScreen extends StatelessWidget {
  const PropertyLocationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = findOrPutController(() => PropertyListingController());
    return ListingWizardScaffold(
      step: 2,
      stepLabel: 'Location',
      title: 'Location',
      onContinue: () {
        if (controller.finishStep(2)) context.push(RoutePaths.listingPrice);
      },
      child: Obx(() {
        final draft = controller.draft.value;
        final filled = controller.filledIn.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AddressField(key: ValueKey('address-$filled'), controller: controller),
            const SizedBox(height: 6),
            Text(
              draft.latitude != null
                  ? 'Pinned on the map.'
                  : 'Pick a suggestion to pin the home on the map, or type the full address.',
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    key: ValueKey('city-$filled'),
                    label: 'City',
                    hint: 'Enter city',
                    initialValue: draft.city,
                    onChanged: (v) => controller.edit((d) => d.copyWith(city: v)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    key: ValueKey('zip-$filled'),
                    label: 'PIN code',
                    hint: 'Enter pincode',
                    initialValue: draft.zip,
                    keyboardType: TextInputType.number,
                    onChanged: (v) => controller.edit((d) => d.copyWith(zip: v)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            AppDropdown(
              label: 'State',
              value: draft.state,
              options: controller.states,
              onChanged: (v) => controller.edit((d) => d.copyWith(state: v)),
            ),
            if (controller.choicesFailed.value)
              TextButton(
                onPressed: controller.loadChoices,
                child: const Text('Could not load the states. Tap to try again.'),
              ),
            const SizedBox(height: 20),
            AppTextField(
              key: ValueKey('postal-$filled'),
              label: 'Postal address (if different)',
              hint: 'As written on letters and bills',
              initialValue: draft.postalAddress,
              onChanged: (v) => controller.edit((d) => d.copyWith(postalAddress: v)),
            ),
          ],
        );
      }),
    );
  }
}
