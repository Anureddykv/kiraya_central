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
        final titleVal = controller.draft.value.title.trim();
        if (titleVal.isEmpty) {
          controller.validationError.value = 'Give the listing a title';
          return;
        }
        if (controller.finishStep(1)) {
          context.push(RoutePaths.listingLocation);
        }
      },
      child: Obx(() {
        final draft = controller.draft.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(
              key: ValueKey('title-${controller.filledIn.value}'),
              label: 'Title',
              hint: 'e.g. Spacious 2 BHK near the metro',
              initialValue: draft.title,
              onChanged: (v) => controller.edit((d) => d.copyWith(title: v)),
            ),
            const SizedBox(height: 20),
            Text('Listing type', style: AppTextStyles.medium14),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: SelectChip(
                    label: 'For rent',
                    selected: draft.isRent,
                    onTap: () => controller.edit(
                      (d) => d.copyWith(listingType: PropertyDraft.forRent),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SelectChip(
                    label: 'For sale',
                    selected: !draft.isRent,
                    onTap: () => controller.edit(
                      (d) => d.copyWith(listingType: PropertyDraft.forSale),
                    ),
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
                for (final t in PropertyDraft.propertyTypes.keys)
                  SelectChip(
                    label: t,
                    isPill: true,
                    selected: draft.propertyType == t,
                    onTap: () =>
                        controller.edit((d) => d.copyWith(propertyType: t)),
                  ),
              ],
            ),
            if (!draft.isPlot) ...[
              const SizedBox(height: 20),
              Text('BHK', style: AppTextStyles.medium14),
              const SizedBox(height: 8),
              Row(
                spacing: 8,
                children: [
                  for (final n in PropertyDraft.bhkOptions.keys)
                    Expanded(
                      child: SelectChip(
                        label: n,
                        selected: draft.bhk == n,
                        onTap: () => controller.edit((d) => d.copyWith(bhk: n)),
                      ),
                    ),
                ],
              ),
            ],
          ],
        );
      }),
    );
  }
}
