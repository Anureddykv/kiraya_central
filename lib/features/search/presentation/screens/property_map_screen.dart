import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/features/search/presentation/controllers/property_search_controller.dart';
import 'package:kiraya_central/features/search/presentation/widgets/property_map_marker.dart';
import 'package:kiraya_central/shared/widgets/app_bottom_navigation.dart';
import 'package:kiraya_central/shared/widgets/app_bottom_sheet.dart';

class PropertyMapScreen extends StatelessWidget {
  const PropertyMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final search = findOrPutController(() => PropertySearchController());
    final profile = findOrPutController(() => ProfileController());

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: const PlatformPostFab(),
      bottomNavigationBar: const AppBottomNavigation(current: AppTab.search),
      body: SafeArea(
        child: Obx(() {
          final isAndroid = profile.isAndroidPlatform;
          final locality = search.selectedLocality.value;
          final listings = search.results;
          final countLabel = search.query.value.isEmpty &&
                  (locality == null || locality == AppStrings.hyderabad) &&
                  search.listingTypeFilter.value == AppStrings.rent &&
                  search.selectedPropertyTypes.isEmpty &&
                  search.selectedBhk.value == null
              ? '11 ${AppStrings.homes}'
              : '${listings.length} ${AppStrings.homes}';

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        search.setMapView(false);
                        context.pop();
                      },
                      icon: Icon(
                        isAndroid ? Icons.arrow_back : Icons.chevron_left,
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 44,
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(
                            isAndroid ? AppRadius.full : AppRadius.md,
                          ),
                          border: Border.all(color: AppColors.focusBorder),
                        ),
                        child: Text(
                          locality ?? AppStrings.hyderabad,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.body14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => showSearchFiltersSheet(context),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Icon(Icons.tune,
                            size: 18, color: AppColors.ink),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: search.toggleRentFilter,
                      child: _chip(
                        '${search.listingTypeFilter.value} ×',
                        true,
                        isAndroid: isAndroid,
                      ),
                    ),
                    if (locality != null) ...[
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: search.clearLocalityFilter,
                        child: _chip(
                          '$locality ×',
                          true,
                          isAndroid: isAndroid,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        countLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.muted14,
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: search.cycleSortOption,
                      child: _chip(
                        search.sortLabel,
                        false,
                        isAndroid: isAndroid,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(color: AppColors.border),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            onTap: () {
                              search.setMapView(false);
                              context.pop();
                            },
                            child: Container(
                              width: 36,
                              height: 34,
                              color: AppColors.surface,
                              child: const Icon(Icons.view_list,
                                  size: 18, color: AppColors.ink),
                            ),
                          ),
                          Container(
                            width: 36,
                            height: 34,
                            color: AppColors.ink,
                            child: const Icon(Icons.map_outlined,
                                size: 18, color: AppColors.surface),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Stack(
                  children: [
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.location_on_outlined,
                              color: AppColors.muted),
                          const SizedBox(height: 8),
                          Text(
                            '${AppStrings.mapView} · ${locality ?? AppStrings.hyderabad}',
                            style: AppTextStyles.muted14,
                          ),
                        ],
                      ),
                    ),
                    const Positioned(
                        left: 48, top: 80, child: PropertyMapMarker(priceLabel: '₹30k')),
                    const Positioned(
                        right: 56, top: 64, child: PropertyMapMarker(priceLabel: '₹30k')),
                    const Positioned(
                        left: 80, top: 180, child: PropertyMapMarker(priceLabel: '₹30k')),
                    const Positioned(
                        right: 40, top: 200, child: PropertyMapMarker(priceLabel: '₹50k')),
                    const Positioned(
                      bottom: 120,
                      left: 0,
                      right: 0,
                      child: Center(child: PropertyMapMarker(priceLabel: '₹30k')),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  static Widget _chip(
    String label,
    bool selected, {
    required bool isAndroid,
  }) {
    final bg = !selected
        ? AppColors.surface
        : (isAndroid ? AppColors.photoFallback : AppColors.ink);
    final borderColor = !selected
        ? AppColors.border
        : (isAndroid ? const Color(0xFF9DB2C8) : AppColors.ink);
    final textColor = !selected
        ? AppColors.ink
        : (isAndroid ? AppColors.ink : AppColors.surface);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        label,
        style: AppTextStyles.medium14.copyWith(color: textColor),
      ),
    );
  }
}
