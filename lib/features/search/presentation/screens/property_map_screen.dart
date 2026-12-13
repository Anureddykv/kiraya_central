import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/search/presentation/controllers/property_search_controller.dart';
import 'package:kiraya_central/shared/widgets/app_bottom_navigation.dart';

class PropertyMapScreen extends StatelessWidget {
  const PropertyMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final search = findOrPutController(() => PropertySearchController());
    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: const AppBottomNavigation(current: AppTab.search),
      body: SafeArea(
        child: Obx(() {
          final locality = search.selectedLocality.value;
          final listings = search.results;
          final countLabel = search.query.value.isEmpty &&
                  (locality == null || locality == 'Hyderabad') &&
                  search.isRentOnly.value
              ? '11 homes'
              : '${listings.length} homes';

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
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Container(
                        height: 44,
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: AppColors.focusBorder),
                        ),
                        child: Text(
                          locality ?? 'Hyderabad',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.body14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: search.toggleRentFilter,
                      child: _icon(Icons.tune),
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
                        search.isRentOnly.value ? 'Rent ×' : 'Buy ×',
                        true,
                      ),
                    ),
                    if (locality != null) ...[
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: search.clearLocalityFilter,
                        child: _chip('$locality ×', true),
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
                      child: _chip(search.sortLabel, false),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        search.setMapView(false);
                        context.pop();
                      },
                      child: _icon(Icons.view_list),
                    ),
                    const SizedBox(width: 4),
                    _icon(Icons.map_outlined, filled: true),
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
                          const Icon(Icons.location_on, color: AppColors.muted),
                          const SizedBox(height: 8),
                          Text('Map view · ${locality ?? 'Hyderabad'}'),
                        ],
                      ),
                    ),
                    const Positioned(left: 48, top: 80, child: _PricePin('₹30k')),
                    const Positioned(right: 56, top: 64, child: _PricePin('₹30k')),
                    const Positioned(left: 80, top: 180, child: _PricePin('₹30k')),
                    const Positioned(right: 40, top: 200, child: _PricePin('₹50k')),
                    const Positioned(
                      bottom: 120,
                      left: 0,
                      right: 0,
                      child: Center(child: _PricePin('₹30k')),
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

  static Widget _chip(String label, bool selected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: selected ? AppColors.ink : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: selected ? AppColors.ink : AppColors.border),
      ),
      child: Text(
        label,
        style: AppTextStyles.medium14.copyWith(
          color: selected ? AppColors.surface : AppColors.ink,
        ),
      ),
    );
  }

  static Widget _icon(IconData icon, {bool filled = false}) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: filled ? AppColors.ink : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.border),
      ),
      child: Icon(icon, size: 18, color: filled ? AppColors.surface : AppColors.ink),
    );
  }
}

class _PricePin extends StatelessWidget {
  const _PricePin(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: AppTextStyles.medium14.copyWith(color: AppColors.surface),
      ),
    );
  }
}
