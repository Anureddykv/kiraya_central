import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/features/search/presentation/controllers/property_search_controller.dart';
import 'package:kiraya_central/shared/widgets/app_button.dart';

Future<void> showSearchFiltersSheet(BuildContext context) {
  final search = findOrPutController(() => PropertySearchController());
  final profile = findOrPutController(() => ProfileController());

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.9,
        maxChildSize: 0.95,
        minChildSize: 0.6,
        builder: (_, scrollController) {
          return Obx(() {
            final isAndroid = profile.isAndroidPlatform;
            final budget = search.budgetRange.value;
            final resultCount = search.totalCount.value;

            return Column(
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(16)),
                    border: Border(bottom: BorderSide(color: AppColors.border)),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        icon: const Icon(Icons.close,
                            size: 20, color: AppColors.ink),
                      ),
                      Text('Filters', style: AppTextStyles.h3),
                      const Spacer(),
                      TextButton(
                        onPressed: search.resetFilters,
                        child: Text('Reset', style: AppTextStyles.muted14),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                    children: [
                      Text('Listing type', style: AppTextStyles.medium14),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final t in [AppStrings.rent, AppStrings.buy, PropertySearchController.rentOrBuy])
                            _filterChip(
                              label: t,
                              selected: search.listingTypeFilter.value == t,
                              isAndroid: isAndroid,
                              onTap: () => search.setListingTypeFilter(t),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text('Property type', style: AppTextStyles.medium14),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final t
                              in search.propertyTypes.keys)
                            _filterChip(
                              label: t,
                              selected:
                                  search.selectedPropertyTypes.contains(t),
                              isAndroid: isAndroid,
                              onTap: () => search.togglePropertyType(t),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text('BHK', style: AppTextStyles.medium14),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final b in PropertySearchController.roomBuckets.keys)
                            _filterChip(
                              label: b,
                              selected: search.selectedBhk.value == b,
                              isAndroid: isAndroid,
                              onTap: () => search.setBhkFilter(b),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      if (search.hasBudget) ...[
                        Text(search.budgetLabel, style: AppTextStyles.medium14),
                        const SizedBox(height: 8),
                        RangeSlider(
                          values: budget,
                          min: search.defaultBudget.start,
                          max: search.defaultBudget.end,
                          divisions: search.isBuy ? 49 : 19,
                          activeColor: AppColors.ink,
                          inactiveColor: AppColors.photoFallback,
                          onChanged: search.previewBudgetRange,
                          onChangeEnd: search.setBudgetRange,
                        ),
                        const SizedBox(height: 16),
                      ],
                      Text('Furnishing', style: AppTextStyles.medium14),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final f
                              in search.furnishingOptions.keys)
                            _filterChip(
                              label: f,
                              selected: search.selectedFurnishing.value == f,
                              isAndroid: isAndroid,
                              onTap: () => search.setFurnishingFilter(f),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text('Bathrooms', style: AppTextStyles.medium14),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final b in PropertySearchController.roomBuckets.keys)
                            _filterChip(
                              label: b,
                              selected: search.selectedBathrooms.value == b,
                              isAndroid: isAndroid,
                              onTap: () => search.setBathroomsFilter(b),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text('Distance / Radius', style: AppTextStyles.medium14),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final r in PropertySearchController.radiusOptions)
                            _filterChip(
                              label: r,
                              selected: search.selectedRadius.value == r,
                              isAndroid: isAndroid,
                              onTap: () => search.setRadius(r),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: AppButton(
                    label: resultCount == 1 ? 'Show 1 result' : 'Show $resultCount results',
                    onPressed: () => Navigator.of(sheetContext).pop(),
                  ),
                ),
              ],
            );
          });
        },
      );
    },
  );
}

Widget _filterChip({
  required String label,
  required bool selected,
  required bool isAndroid,
  required VoidCallback onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: selected ? AppColors.ink : AppColors.surface,
        borderRadius: BorderRadius.circular(
          isAndroid ? AppRadius.sm : AppRadius.full,
        ),
        border: Border.all(
          color: selected ? AppColors.ink : AppColors.border,
        ),
      ),
      child: Text(
        label,
        style: AppTextStyles.body14.copyWith(
          color: selected ? AppColors.surface : AppColors.muted,
          fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
        ),
      ),
    ),
  );
}
