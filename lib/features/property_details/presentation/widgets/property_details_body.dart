import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/features/property_details/presentation/controllers/property_details_controller.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';
import 'package:kiraya_central/shared/widgets/app_button.dart';
import 'package:kiraya_central/features/property_details/presentation/widgets/nearby_places.dart';
import 'package:kiraya_central/features/property_details/presentation/widgets/schedule_visit_sheet.dart';
import 'package:kiraya_central/shared/widgets/app_network_image.dart';
import 'package:kiraya_central/shared/widgets/app_top_notification.dart';
import 'package:kiraya_central/shared/widgets/listing_cards.dart';

class PropertyDetailsBody extends StatefulWidget {
  const PropertyDetailsBody({super.key, required this.listing});

  final DemoListing listing;

  @override
  State<PropertyDetailsBody> createState() => _PropertyDetailsBodyState();
}

class _PropertyDetailsBodyState extends State<PropertyDetailsBody> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<String> _galleryImages(DemoListing listing) {
    if (listing.images.isNotEmpty) return listing.images;
    return [listing.image];
  }

  Future<void> _openScheduleVisitSheet(
    BuildContext context,
    PropertyDetailsController details,
    DemoListing listing,
  ) async {
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => ScheduleVisitSheet(listing: listing),
    );
    if (sent == true && context.mounted) {
      showTopNotification(context, 'Visit requested. The owner will contact you.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final listing = widget.listing;
    final details = findOrPutController(() => PropertyDetailsController());
    final favorites = findOrPutController(() => FavoritesController());
    final profile = findOrPutController(() => ProfileController());
    final images = _galleryImages(listing);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    children: [
                      SizedBox(
                        height: 288,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            PageView.builder(
                              controller: _pageController,
                              itemCount: images.length,
                              onPageChanged: details.setPhotoIndex,
                              itemBuilder: (_, index) => AppNetworkImage(
                                imageUrl: images[index],
                                fit: BoxFit.cover,
                              ),
                            ),
                            const IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0x99000000),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              child: SafeArea(
                                bottom: false,
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(8, 8, 8, 0),
                                  child: Row(
                                    children: [
                                      Obx(
                                        () => _circle(
                                          profile.isAndroidPlatform
                                              ? Icons.arrow_back
                                              : Icons.chevron_left,
                                          () => context.pop(),
                                        ),
                                      ),
                                      const Spacer(),
                                      Obx(() {
                                        final saved =
                                            favorites.isSaved(listing);
                                        return _circle(
                                          saved
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          () => toggleSavedHome(context, listing),
                                        );
                                      }),
                                      const SizedBox(width: 8),
                                      _circle(Icons.share, () => details.shareProperty(listing, context)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            if (!listing.isSale)
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 14,
                                child: Obx(() {
                                  final active =
                                      details.currentPhotoIndex.value;
                                  return Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: List.generate(images.length, (i) {
                                      return Container(
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 2.5,
                                        ),
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: i == active
                                              ? AppColors.surface
                                              : const Color(0x80FFFFFF),
                                        ),
                                      );
                                    }),
                                  );
                                }),
                              ),
                            Positioned(
                              right: 16,
                              bottom: 16,
                              child: Obx(() {
                                final current =
                                    details.currentPhotoIndex.value + 1;
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xA6000000),
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.full),
                                  ),
                                  child: Text(
                                    images.length <= 1
                                        ? '1/1'
                                        : '$current/${images.length}',
                                    style: AppTextStyles.caption.copyWith(
                                      color: AppColors.surface,
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                      ),
                      if (!listing.isSale)
                        Container(
                          height: 57,
                          color: AppColors.background,
                          child: ListView.separated(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            scrollDirection: Axis.horizontal,
                            itemCount: images.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (_, index) {
                              return Obx(() {
                                final active =
                                    details.currentPhotoIndex.value == index;
                                return GestureDetector(
                                  onTap: () {
                                    details.setPhotoIndex(index);
                                    _pageController.animateToPage(
                                      index,
                                      duration:
                                          const Duration(milliseconds: 200),
                                      curve: Curves.easeOut,
                                    );
                                  },
                                  child: Container(
                                    width: 56,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: active
                                            ? AppColors.ink
                                            : Colors.transparent,
                                        width: 2,
                                      ),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: AppNetworkImage(
                                      imageUrl: images[index],
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                );
                              });
                            },
                          ),
                        ),
                    ],
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      Text(
                        listing.priceLabel,
                        style: AppTextStyles.h1.copyWith(height: 32 / 24),
                      ),
                      if (listing.isNegotiable) ...[
                        const SizedBox(height: 4),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(color: AppColors.border),
                              borderRadius: BorderRadius.circular(AppRadius.full),
                            ),
                            child: Text('Negotiable', style: AppTextStyles.caption),
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Text(listing.title, style: AppTextStyles.h2),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: AppColors.muted,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              listing.locationLine,
                              style: AppTextStyles.muted14,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _stat(
                              'BHK',
                              listing.beds,
                            ),
                            const SizedBox(width: 8),
                            _stat('Baths', listing.baths),
                            const SizedBox(width: 8),
                            _stat('Area', listing.sqft),
                            const SizedBox(width: 8),
                            _stat('Furnishing', listing.furnishing),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text('Overview', style: AppTextStyles.h3),
                      const SizedBox(height: 8),
                      _kv('Year built', listing.yearBuilt),
                      _kv('Parking', listing.parking),
                      _kv('Possession', listing.possession),
                      const SizedBox(height: 20),
                      Text('Description', style: AppTextStyles.h3),
                      const SizedBox(height: 8),
                      Text(
                        listing.description,
                        style: AppTextStyles.body14.copyWith(
                          color: const Color(0xCC0D151C),
                          height: 22.75 / 14,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text('Amenities', style: AppTextStyles.h3),
                      const SizedBox(height: 8),
                      Obx(() {
                        final expanded = details.showAllAmenities.value;
                        final visibleAmenities = expanded
                            ? listing.amenities
                            : listing.amenities.take(6);
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final a in visibleAmenities)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.photoFallback,
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.full,
                                      ),
                                      border:
                                          Border.all(color: AppColors.border),
                                    ),
                                    child: Text(a, style: AppTextStyles.caption),
                                  ),
                              ],
                            ),
                            if (listing.amenities.length > 6)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: GestureDetector(
                                  onTap: details.toggleShowAllAmenities,
                                  child: Text(
                                    expanded ? 'Show fewer' : 'Show all ${listing.amenities.length}',
                                    style: AppTextStyles.medium14,
                                  ),
                                ),
                              ),
                          ],
                        );
                      }),
                      if (listing.videoUrls.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Text('Videos', style: AppTextStyles.h3),
                        for (final (i, url) in listing.videoUrls.indexed) ...[
                          const SizedBox(height: 8),
                          AppButton(
                            label: listing.videoUrls.length == 1 ? 'Watch the video' : 'Watch video ${i + 1}',
                            icon: Icons.play_circle_outline,
                            variant: AppButtonVariant.outline,
                            onPressed: () => details.openVideo(url),
                          ),
                        ],
                      ],
                      const SizedBox(height: 20),
                      Text('Location', style: AppTextStyles.h3),
                      const SizedBox(height: 8),
                      _PropertyMapPreview(
                        listing: listing,
                        onTap: () => details.openGoogleMaps(listing, context),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => details.openGoogleMaps(listing, context),
                            child: Text(
                              'Get directions',
                              style: AppTextStyles.medium14.copyWith(
                                color: AppColors.ink,
                                decoration: TextDecoration.underline,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 24),
                          GestureDetector(
                            onTap: () => details.openGoogleMaps(listing, context),
                            child: Text(
                              'Open in Google Maps',
                              style: AppTextStyles.medium14.copyWith(
                                color: AppColors.ink,
                                decoration: TextDecoration.underline,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      NearbyPlaces(key: ValueKey(listing.key), listing: listing),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(17),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: AppColors.photoFallback,
                              child: Text('KC', style: AppTextStyles.medium14),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Listed by Kiraya Central',
                                  style: AppTextStyles.body14,
                                ),
                                Text(
                                  listing.isVerified ? 'Ownership documents checked' : 'Not verified yet',
                                  style: AppTextStyles.caption.copyWith(
                                    color: listing.isVerified ? const Color(0xFF10B981) : AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ]),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: AppColors.background,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: AppButton(
                    label: 'Call',
                    variant: AppButtonVariant.outline,
                    icon: Icons.phone_outlined,
                    iconSize: 16,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    height: 48,
                    enabled: listing.hasPhone,
                    onPressed: () =>
                        details.makePhoneCall(listing.telephone!, context),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 5,
                  child: AppButton(
                    label: 'WhatsApp',
                    variant: AppButtonVariant.outline,
                    icon: Icons.chat_bubble_outline,
                    iconSize: 16,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    height: 48,
                    enabled: listing.hasPhone,
                    onPressed: () => details.openWhatsApp(
                      listing.telephone!,
                      listing.title,
                      context,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 5,
                  child: Obx(() {
                    final scheduled = details.isVisitScheduled(listing);
                    return AppButton(
                      label: scheduled ? 'Requested' : 'Schedule',
                      icon: Icons.calendar_today_outlined,
                      iconSize: 16,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      labelStyle: AppTextStyles.medium14.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.surface,
                      ),
                      height: 48,
                      enabled: !scheduled,
                      onPressed: () =>
                          _openScheduleVisitSheet(context, details, listing),
                    );
                  }),
                ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _circle(IconData icon, VoidCallback onTap) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(icon, color: AppColors.surface),
    );
  }

  static Widget _stat(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.photoFallback,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value.isEmpty ? '—' : value,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(k, style: AppTextStyles.muted14)),
          Expanded(child: Text(v.isEmpty ? '—' : v, style: AppTextStyles.medium14)),
        ],
      ),
    );
  }
}

class _PropertyMapPreview extends StatefulWidget {
  const _PropertyMapPreview({required this.listing, required this.onTap});
  final DemoListing listing;
  final VoidCallback onTap;

  @override
  State<_PropertyMapPreview> createState() => _PropertyMapPreviewState();
}

class _PropertyMapPreviewState extends State<_PropertyMapPreview> {
  GoogleMapController? _mapController;

  @override
  void didUpdateWidget(_PropertyMapPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.listing.latitude != widget.listing.latitude ||
        oldWidget.listing.longitude != widget.listing.longitude) {
      _updateCamera();
    }
  }

  void _updateCamera() {
    if (_mapController != null &&
        widget.listing.latitude != null &&
        widget.listing.longitude != null) {
      _mapController!.animateCamera(
        CameraUpdate.newLatLng(
          LatLng(widget.listing.latitude!, widget.listing.longitude!),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.listing.latitude == null || widget.listing.longitude == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 18, color: AppColors.ink),
                const SizedBox(width: 8),
                Text('Address & Pincode', style: AppTextStyles.medium14.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              widget.listing.fullAddress.isNotEmpty
                  ? widget.listing.fullAddress
                  : widget.listing.locationLine,
              style: AppTextStyles.body14,
            ),
            if (widget.listing.zip != null &&
                widget.listing.zip!.isNotEmpty &&
                !widget.listing.fullAddress.contains(widget.listing.zip!)) ...[
              const SizedBox(height: 4),
              Text('PIN Code: ${widget.listing.zip}', style: AppTextStyles.muted14),
            ],
          ],
        ),
      );
    }

    final target = LatLng(widget.listing.latitude!, widget.listing.longitude!);

    return GestureDetector(
      onTap: widget.onTap,
      child: SizedBox(
        height: 160,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Stack(
            fit: StackFit.expand,
            children: [
              GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: target,
                  zoom: 14,
                ),
                markers: {
                  Marker(
                    markerId: MarkerId(widget.listing.key),
                    position: target,
                    infoWindow: InfoWindow(
                      title: widget.listing.title,
                      snippet: widget.listing.priceLabel,
                    ),
                  ),
                },
                onMapCreated: (controller) {
                  _mapController = controller;
                  _updateCamera();
                },
                zoomControlsEnabled: false,
                scrollGesturesEnabled: true,
                zoomGesturesEnabled: true,
                tiltGesturesEnabled: false,
                rotateGesturesEnabled: false,
                myLocationEnabled: false,
                myLocationButtonEnabled: false,
              ),
              Positioned(
                bottom: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 4)],
                  ),
                  child: Text('Tap to open maps', style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
