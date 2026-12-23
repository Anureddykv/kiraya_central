import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/property_listing/domain/entities/property_draft.dart';
import 'package:kiraya_central/features/property_listing/presentation/controllers/property_listing_controller.dart';
import 'package:kiraya_central/features/property_listing/presentation/widgets/listing_wizard_scaffold.dart';
import 'package:kiraya_central/shared/widgets/app_dropdown.dart';
import 'package:kiraya_central/shared/widgets/app_text_field.dart';

class PropertyPriceAndSizeScreen extends StatelessWidget {
  const PropertyPriceAndSizeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = findOrPutController(() => PropertyListingController());
    return ListingWizardScaffold(
      step: 3,
      stepLabel: 'Price & size',
      title: 'Price & size',
      onContinue: () {
        if (controller.finishStep(3)) context.push(RoutePaths.listingDetails);
      },
      child: Obx(() {
        final draft = controller.draft.value;
        final filled = controller.filledIn.value;
        return Column(
          children: [
            AppTextField(
              key: ValueKey('price-$filled'),
              label: draft.isRent ? 'Monthly rent (₹)' : 'Expected price (₹)',
              hint: draft.isRent ? 'e.g. 25000' : 'e.g. 7500000',
              initialValue: draft.price,
              keyboardType: TextInputType.number,
              onChanged: (v) => controller.edit((d) => d.copyWith(price: v)),
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    key: ValueKey('area-$filled'),
                    label: 'Area',
                    hint: 'e.g. 1200',
                    initialValue: draft.area,
                    keyboardType: TextInputType.number,
                    onChanged: (v) => controller.edit((d) => d.copyWith(area: v)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppDropdown(
                    label: 'Unit',
                    value: draft.areaUnit,
                    options: PropertyDraft.areaUnits.keys.toList(),
                    onChanged: (v) =>
                        controller.edit((d) => d.copyWith(areaUnit: v)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    key: ValueKey('year-$filled'),
                    label: 'Year built',
                    hint: 'e.g. 2022',
                    initialValue: draft.yearBuilt,
                    keyboardType: TextInputType.number,
                    onChanged: (v) =>
                        controller.edit((d) => d.copyWith(yearBuilt: v)),
                  ),
                ),
                if (!draft.isPlot) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppDropdown(
                      label: 'Bathrooms',
                      value: draft.bathrooms,
                      options: PropertyDraft.bathroomOptions,
                      onChanged: (v) =>
                          controller.edit((d) => d.copyWith(bathrooms: v)),
                    ),
                  ),
                ],
              ],
            ),
          ],
        );
      }),
    );
  }
}
