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
import 'package:kiraya_central/shared/widgets/app_dropdown.dart';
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
                  child: InkWell(
                    onTap: () => controller.edit(
                      (d) => d.copyWith(listingType: PropertyDraft.forRent),
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      decoration: BoxDecoration(
                        color: draft.isRent ? AppColors.surface : AppColors.background,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(
                          color: draft.isRent ? AppColors.ink : AppColors.border,
                          width: draft.isRent ? 2 : 1,
                        ),
                        boxShadow: draft.isRent
                            ? const [BoxShadow(color: Color(0x11000000), blurRadius: 8, offset: Offset(0, 2))]
                            : null,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.home_outlined,
                            size: 20,
                            color: draft.isRent ? AppColors.ink : AppColors.muted,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'For rent',
                              style: AppTextStyles.medium14.copyWith(
                                fontWeight: FontWeight.w600,
                                color: draft.isRent ? AppColors.ink : AppColors.muted,
                              ),
                            ),
                          ),
                          Radio<bool>(
                            value: true,
                            groupValue: draft.isRent,
                            activeColor: AppColors.ink,
                            visualDensity: VisualDensity.compact,
                            onChanged: (_) => controller.edit(
                              (d) => d.copyWith(listingType: PropertyDraft.forRent),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: () => controller.edit(
                      (d) => d.copyWith(listingType: PropertyDraft.forSale),
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      decoration: BoxDecoration(
                        color: !draft.isRent ? AppColors.surface : AppColors.background,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(
                          color: !draft.isRent ? AppColors.ink : AppColors.border,
                          width: !draft.isRent ? 2 : 1,
                        ),
                        boxShadow: !draft.isRent
                            ? const [BoxShadow(color: Color(0x11000000), blurRadius: 8, offset: Offset(0, 2))]
                            : null,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.sell_outlined,
                            size: 20,
                            color: !draft.isRent ? AppColors.ink : AppColors.muted,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'For sale',
                              style: AppTextStyles.medium14.copyWith(
                                fontWeight: FontWeight.w600,
                                color: !draft.isRent ? AppColors.ink : AppColors.muted,
                              ),
                            ),
                          ),
                          Radio<bool>(
                            value: false,
                            groupValue: draft.isRent,
                            activeColor: AppColors.ink,
                            visualDensity: VisualDensity.compact,
                            onChanged: (_) => controller.edit(
                              (d) => d.copyWith(listingType: PropertyDraft.forSale),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            AppDropdown(
              label: 'Property type',
              value: draft.propertyType,
              options: PropertyDraft.propertyTypes.keys.toList(),
              onChanged: (v) => controller.edit((d) => d.copyWith(propertyType: v)),
            ),
            if (!draft.isPlot) ...[
              const SizedBox(height: 20),
              AppDropdown(
                label: 'BHK',
                value: draft.bhk,
                options: PropertyDraft.bhkOptions.keys.toList(),
                onChanged: (v) => controller.edit((d) => d.copyWith(bhk: v)),
              ),
            ],
          ],
        );
      }),
    );
  }
}
