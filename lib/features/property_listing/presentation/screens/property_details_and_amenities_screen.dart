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
            _AmenitiesDropdown(controller: controller, draft: draft),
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

class _AmenitiesDropdown extends StatelessWidget {
  const _AmenitiesDropdown({required this.controller, required this.draft});
  final PropertyListingController controller;
  final PropertyDraft draft;

  @override
  Widget build(BuildContext context) {
    final count = draft.amenityIds.length;
    final label = count == 0 ? 'Select amenities' : '$count amenities selected';

    final selectedAmenities = controller.amenities
        .where((a) => draft.amenityIds.contains(a.id))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Amenities', style: AppTextStyles.medium14),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => _showAmenitiesSheet(context),
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.focusBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: count == 0 ? AppTextStyles.muted14 : AppTextStyles.body14,
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down, color: AppColors.ink),
              ],
            ),
          ),
        ),
        if (selectedAmenities.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in selectedAmenities)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        a.name,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.surface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () => controller.toggleAmenity(a.id),
                        child: const Icon(
                          Icons.close,
                          size: 14,
                          color: AppColors.surface,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  void _showAmenitiesSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, MediaQuery.of(sheetContext).viewInsets.bottom + 24),
            child: SizedBox(
              height: 420,
              child: Obx(() {
                final currentDraft = controller.draft.value;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('Select Amenities', style: AppTextStyles.h2),
                        const Spacer(),
                        TextButton(
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          child: const Text('Done', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.ink)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView(
                        children: [
                          for (final a in controller.amenities)
                            CheckboxListTile(
                              title: Text(a.name, style: AppTextStyles.body14),
                              value: currentDraft.amenityIds.contains(a.id),
                              activeColor: AppColors.ink,
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              onChanged: (_) => controller.toggleAmenity(a.id),
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        );
      },
    );
  }
}
