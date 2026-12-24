import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/features/search/presentation/controllers/property_search_controller.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';
import 'package:kiraya_central/shared/widgets/app_bottom_navigation.dart';
import 'package:kiraya_central/shared/widgets/app_bottom_sheet.dart';
import 'package:kiraya_central/shared/widgets/app_network_image.dart';

class PropertyMapScreen extends StatefulWidget {
  const PropertyMapScreen({super.key});

  @override
  State<PropertyMapScreen> createState() => _PropertyMapScreenState();
}

class _PropertyMapScreenState extends State<PropertyMapScreen> {
  GoogleMapController? _mapController;

  LatLng _calculateMapCenter(List<DemoListing> listings) {
    if (listings.isEmpty) return const LatLng(17.3850, 78.4867);
    double sumLat = 0;
    double sumLng = 0;
    int count = 0;
    for (final l in listings) {
      final lat = l.latitude ?? (17.3850 + ((l.id.hashCode % 100) - 50) * 0.003);
      final lng = l.longitude ?? (78.4867 + (((l.id.hashCode ~/ 100) % 100) - 50) * 0.003);
      sumLat += lat;
      sumLng += lng;
      count++;
    }
    if (count == 0) return const LatLng(17.3850, 78.4867);
    return LatLng(sumLat / count, sumLng / count);
  }

  void _fitMarkers(Set<Marker> markers) {
    if (_mapController == null || markers.isEmpty) return;
    double minLat = 90.0, maxLat = -90.0, minLng = 180.0, maxLng = -180.0;
    for (final m in markers) {
      if (m.position.latitude < minLat) minLat = m.position.latitude;
      if (m.position.latitude > maxLat) maxLat = m.position.latitude;
      if (m.position.longitude < minLng) minLng = m.position.longitude;
      if (m.position.longitude > maxLng) maxLng = m.position.longitude;
    }
    try {
      _mapController!.animateCamera(
        CameraUpdate.newLatLngBounds(
          LatLngBounds(
            southwest: LatLng(minLat - 0.02, minLng - 0.02),
            northeast: LatLng(maxLat + 0.02, maxLng + 0.02),
          ),
          64,
        ),
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final search = findOrPutController(() => PropertySearchController());
    final profile = findOrPutController(() => ProfileController());
    final selectedListing = Rxn<DemoListing>();

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: const PlatformPostFab(),
      bottomNavigationBar: const AppBottomNavigation(current: AppTab.search),
      body: SafeArea(
        child: Obx(() {
          final isAndroid = profile.isAndroidPlatform;
          final locality = search.selectedLocality.value;
          final listings = search.results;
          final total = search.totalCount.value;
          final countLabel = total == 1 ? '1 home' : '$total homes';

          final Set<Marker> markers = {};
          for (final listing in listings) {
            // A home nobody has placed on the map is left off it, not guessed.
            final lat = listing.latitude;
            final lng = listing.longitude;
            if (lat == null || lng == null) continue;
            final latLng = LatLng(lat, lng);

            markers.add(
              Marker(
                markerId: MarkerId(listing.key),
                position: latLng,
                infoWindow: InfoWindow(
                  title: listing.priceLabel,
                  snippet: listing.title,
                ),
                onTap: () {
                  selectedListing.value = listing;
                },
              ),
            );
          }

          final pinnedCount = markers.length;
          final dynamicCenter = _calculateMapCenter(listings);

          if (markers.isNotEmpty && _mapController != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _fitMarkers(markers);
            });
          }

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
                      color: AppColors.ink,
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
                child: Stack(
                  children: [
                    GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: dynamicCenter,
                        zoom: 12,
                      ),
                      markers: markers,
                      myLocationEnabled: false,
                      myLocationButtonEnabled: false,
                      zoomControlsEnabled: true,
                      onMapCreated: (controller) {
                        _mapController = controller;
                        _fitMarkers(markers);
                      },
                    ),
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
