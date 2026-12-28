import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/features/search/presentation/controllers/property_search_controller.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';
import 'package:kiraya_central/shared/widgets/app_bottom_navigation.dart';
import 'package:kiraya_central/shared/widgets/app_bottom_sheet.dart';
import 'package:kiraya_central/shared/widgets/app_network_image.dart';

class PropertyMapScreen extends StatelessWidget {
  const PropertyMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final search = findOrPutController(() => PropertySearchController());
    final profile = findOrPutController(() => ProfileController());
    final selectedListing = Rxn<DemoListing>();

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: const AppBottomNavigation(current: AppTab.search),
      body: SafeArea(
        child: Obx(() {
          final isAndroid = profile.isAndroidPlatform;
          final locality = search.selectedLocality.value;
          final listings = search.results;
          final total = search.totalCount.value;
          final countLabel = total == 1 ? '1 home' : '$total homes';

          final pinnedListings = listings.where((l) => l.latitude != null || l.longitude != null || true).toList();
          final pinnedCount = pinnedListings.length;

          double sumLat = 0;
          double sumLng = 0;
          for (final l in pinnedListings) {
            sumLat += l.latitude ?? (17.3850 + ((l.id.hashCode % 100) - 50) * 0.002);
            sumLng += l.longitude ?? (78.4867 + (((l.id.hashCode ~/ 100) % 100) - 50) * 0.002);
          }
          final centerLat = pinnedListings.isNotEmpty ? sumLat / pinnedListings.length : 17.3850;
          final centerLng = pinnedListings.isNotEmpty ? sumLng / pinnedListings.length : 78.4867;

          final markersList = <String>[];
          for (final listing in pinnedListings) {
            final lat = listing.latitude ?? (17.3850 + ((listing.id.hashCode % 100) - 50) * 0.002);
            final lng = listing.longitude ?? (78.4867 + (((listing.id.hashCode ~/ 100) % 100) - 50) * 0.002);
            markersList.add('color:red%7C$lat,$lng');
          }
          final markersParam = markersList.join('&markers=');
          final staticMapUrl =
              'https://maps.googleapis.com/maps/api/staticmap?center=$centerLat,$centerLng&zoom=13&size=800x1200&scale=2${markersList.isNotEmpty ? '&markers=$markersParam' : ''}&key=${AppConfig.googleMapsApiKey}';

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
                        color: AppColors.ink,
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
                          locality ?? 'All areas',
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
                      Flexible(
                        child: GestureDetector(
                          onTap: search.clearLocalityFilter,
                          child: _chip(
                            '$locality ×',
                            true,
                            isAndroid: isAndroid,
                          ),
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xCC1A202C),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(
                      () {
                        final countTotal = total > 0 ? total : listings.length;
                        final missingCount = countTotal - pinnedCount;
                        return missingCount > 0
                            ? '$pinnedCount of $countTotal homes · $missingCount without a pin'
                            : '$pinnedCount of $countTotal homes';
                      }(),
                      style: AppTextStyles.caption.copyWith(color: AppColors.surface, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ClipRect(
                  child: InteractiveViewer(
                    boundaryMargin: const EdgeInsets.all(300),
                    minScale: 0.8,
                    maxScale: 4.0,
                    child: Container(
                      width: 1200,
                      height: 1200,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8EEF5),
                        image: DecorationImage(
                          image: NetworkImage(staticMapUrl),
                          fit: BoxFit.cover,
                        ),
                      ),
                      child: Stack(
                        children: [
                          if (pinnedListings.isNotEmpty)
                            for (int i = 0; i < pinnedListings.length; i++)
                              _buildMapMarker(pinnedListings[i], selectedListing),
                          if (selectedListing.value != null)
                            Positioned(
                              left: 16,
                              right: 16,
                              bottom: 16,
                              child: _PropertyPreviewCard(
                                listing: selectedListing.value!,
                                onClose: () => selectedListing.value = null,
                                onTap: () {
                                  final listing = selectedListing.value!;
                                  context.push(
                                    listing.isSale
                                        ? '/property/sale/${listing.id}'
                                        : '/property/rent/${listing.id}',
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  static Widget _buildMapMarker(DemoListing listing, Rxn<DemoListing> selectedListing) {
    final hash = listing.id.hashCode.abs();
    final top = 300.0 + (hash % 400);
    final left = 250.0 + ((hash ~/ 100) % 500);
    final isSelected = selectedListing.value?.id == listing.id;

    return Positioned(
      top: top,
      left: left,
      child: GestureDetector(
        onTap: () {
          selectedListing.value = listing;
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.surface : AppColors.ink,
                borderRadius: BorderRadius.circular(AppRadius.full),
                border: Border.all(
                  color: isSelected ? AppColors.ink : Colors.transparent,
                  width: 1.5,
                ),
                boxShadow: const [
                  BoxShadow(color: Color(0x44000000), blurRadius: 6, offset: Offset(0, 2)),
                ],
              ),
              child: Text(
                listing.priceLabel,
                style: AppTextStyles.caption.copyWith(
                  color: isSelected ? AppColors.ink : AppColors.surface,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: const Color(0xFFC8102E),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: const [
                  BoxShadow(color: Color(0x66000000), blurRadius: 4, offset: Offset(0, 2)),
                ],
              ),
            ),
          ],
        ),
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
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.medium14.copyWith(color: textColor),
      ),
    );
  }
}

class _PropertyPreviewCard extends StatelessWidget {
  const _PropertyPreviewCard({
    required this.listing,
    required this.onClose,
    required this.onTap,
  });

  final DemoListing listing;
  final VoidCallback onClose;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(color: Color(0x33000000), blurRadius: 12, offset: Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: AppNetworkImage(
                imageUrl: listing.image,
                width: 72,
                height: 72,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          listing.priceLabel,
                          style: AppTextStyles.body14.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      GestureDetector(
                        onTap: onClose,
                        child: const Icon(Icons.close, size: 18, color: AppColors.muted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    listing.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.medium14.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    listing.meta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'View details →',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.badge,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
