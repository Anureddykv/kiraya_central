import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_guards.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';
import 'package:kiraya_central/shared/widgets/app_network_image.dart';
import 'package:kiraya_central/shared/widgets/app_top_notification.dart';

class HorizontalListingCard extends StatelessWidget {
  const HorizontalListingCard({
    super.key,
    required this.listing,
    required this.onTap,
  });

  final DemoListing listing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 224,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 128,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppNetworkImage(imageUrl: listing.image, fit: BoxFit.cover),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: _HeartChip(listing: listing),
                  ),
                  Positioned(
                    left: 8,
                    bottom: 8,
                    child: _Badge(listing.badge),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    listing.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.medium14.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 17.5 / 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  _Location(listing.locationLine),
                  const SizedBox(height: 6),
                  Text(
                    listing.priceLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body14.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    listing.meta.split(' · ').take(2).join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption,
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

class VerticalListingCard extends StatelessWidget {
  const VerticalListingCard({
    super.key,
    required this.listing,
    required this.onTap,
    this.showMeta = true,
  });

  final DemoListing listing;
  final VoidCallback onTap;
  final bool showMeta;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 361 / 200,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppNetworkImage(imageUrl: listing.image, fit: BoxFit.cover),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: _HeartChip(listing: listing),
                  ),
                  Positioned(
                    left: 8,
                    bottom: 8,
                    child: _Badge(listing.badge),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    listing.title,
                    style: AppTextStyles.medium14.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  _Location(listing.locationLine),
                  const SizedBox(height: 6),
                  Text(
                    listing.priceLabel,
                    style: AppTextStyles.body14.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (showMeta) ...[
                    const SizedBox(height: 2),
                    Text(listing.meta, style: AppTextStyles.caption),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CompactListingRow extends StatelessWidget {
  const CompactListingRow({
    super.key,
    required this.listing,
    required this.onTap,
  });

  final DemoListing listing;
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
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: AppNetworkImage(
                imageUrl: listing.image,
                width: 80,
                height: 80,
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
                          listing.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.medium14.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _HeartIconButton(listing: listing),
                    ],
                  ),
                  const SizedBox(height: 2),
                  _Location(listing.locationLine),
                  const SizedBox(height: 4),
                  Text(
                    listing.priceLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body14.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    listing.meta.split(' · ').take(2).join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption,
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

/// The heart's tap, wherever it is drawn: saves for a member, asks a visitor to sign in.
Future<void> toggleSavedHome(BuildContext context, DemoListing listing) async {
  if (!isSignedIn) {
    showTopNotification(context, 'Sign in to save homes');
    context.push(RoutePaths.login);
    return;
  }
  final problem = await findOrPutController(() => FavoritesController())
      .toggleSaved(listing);
  if (problem != null && context.mounted) showTopError(context, problem);
}

class _HeartChip extends StatelessWidget {
  const _HeartChip({required this.listing});
  final DemoListing listing;

  @override
  Widget build(BuildContext context) {
    final favorites = findOrPutController(() => FavoritesController());
    return Obx(() {
      final saved = favorites.isSaved(listing);
      return GestureDetector(
        onTap: () => toggleSavedHome(context, listing),
        child: Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            color: Color(0xE6FFFFFF),
            shape: BoxShape.circle,
          ),
          child: Icon(
            saved ? Icons.favorite : Icons.favorite_border,
            size: 15,
            color: saved ? AppColors.badge : AppColors.ink,
            semanticLabel: saved ? 'Remove from saved' : 'Save',
          ),
        ),
      );
    });
  }
}

class _HeartIconButton extends StatelessWidget {
  const _HeartIconButton({required this.listing});

  final DemoListing listing;

  @override
  Widget build(BuildContext context) {
    final favorites = findOrPutController(() => FavoritesController());
    return Obx(() {
      final saved = favorites.isSaved(listing);
      return GestureDetector(
        onTap: () => toggleSavedHome(context, listing),
        child: Icon(
          saved ? Icons.favorite : Icons.favorite_border,
          size: 16,
          color: saved ? AppColors.badge : AppColors.ink,
          semanticLabel: saved ? 'Remove from saved' : 'Save',
        ),
      );
    });
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(color: AppColors.surface),
      ),
    );
  }
}

class _Location extends StatelessWidget {
  const _Location(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.location_on_outlined, size: 11, color: AppColors.muted),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption,
          ),
        ),
      ],
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.onSeeAll,
  });

  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.title,
            ),
          ),
          if (onSeeAll != null)
            GestureDetector(
              onTap: onSeeAll,
              child: Row(
                children: [
                  Text('See all', style: AppTextStyles.muted14),
                  const Icon(
                    Icons.chevron_right,
                    size: 14,
                    color: AppColors.muted,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
