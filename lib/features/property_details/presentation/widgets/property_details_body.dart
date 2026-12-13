import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:kiraya_central/features/property_details/presentation/controllers/property_details_controller.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';
import 'package:kiraya_central/shared/widgets/app_button.dart';

class PropertyDetailsBody extends StatelessWidget {
  const PropertyDetailsBody({super.key, required this.listing});

  final DemoListing listing;

  @override
  Widget build(BuildContext context) {
    final details = findOrPutController(() => PropertyDetailsController());
    final favorites = findOrPutController(() => FavoritesController());
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 288,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(listing.image, fit: BoxFit.cover),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0x99000000), Colors.transparent],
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
                              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                              child: Row(
                                children: [
                                  _circle(Icons.chevron_left, () => context.pop()),
                                  const Spacer(),
                                  Obx(() {
                                    final saved = favorites.isSaved(listing.id);
                                    return _circle(
                                      saved
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      () => favorites.toggleSaved(listing.id),
                                    );
                                  }),
                                  const SizedBox(width: 8),
                                  _circle(Icons.ios_share, () {}),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 16,
                          bottom: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xA6000000),
                              borderRadius: BorderRadius.circular(AppRadius.full),
                            ),
                            child: Text(
                              listing.isSale ? '1/1' : '1/12',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.surface,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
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
                              listing.isSale
                                  ? listing.locationLine
                                  : 'High Tension Road, Kondapur, Hyderabad',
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
                              listing.meta.split(' ').first,
                            ),
                            const SizedBox(width: 8),
                            _stat('Baths', listing.baths),
                            const SizedBox(width: 8),
                            _stat('Sq ft', listing.sqft),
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
                      _kv('Possession', 'Ready to move'),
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
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final a in listing.amenities)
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
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Text(a, style: AppTextStyles.caption),
                            ),
                        ],
                      ),
                      if (listing.isSale)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Obx(
                            () => GestureDetector(
                              onTap: details.toggleShowAllAmenities,
                              child: Text(
                                details.showAllAmenities.value
                                    ? 'Show fewer'
                                    : 'Show all 12',
                                style: AppTextStyles.medium14,
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),
                      Text('Location', style: AppTextStyles.h3),
                      const SizedBox(height: 8),
                      Container(
                        height: 128,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.photoFallback,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.location_on_outlined, size: 18),
                            const SizedBox(height: 4),
                            Text(
                              listing.isSale
                                  ? listing.locationLine
                                  : 'High Tension Road, Kondapur, Hyderabad',
                              style: AppTextStyles.caption,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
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
                                Text('Verified agent', style: AppTextStyles.caption),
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
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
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
                    onPressed: () {},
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
                    onPressed: () {},
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 5,
                  child: Obx(() {
                    final scheduled = details.isVisitScheduled(listing.id);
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
                      onPressed: () => details.scheduleVisit(listing),
                    );
                  }),
                ),
              ],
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
            Text(
              value,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.ink,
                fontWeight: FontWeight.w600,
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
          Expanded(child: Text(v, style: AppTextStyles.medium14)),
        ],
      ),
    );
  }
}
