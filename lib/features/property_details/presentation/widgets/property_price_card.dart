import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

class PropertyPriceCard extends StatelessWidget {
  const PropertyPriceCard({super.key, required this.listing});

  final DemoListing listing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          listing.priceLabel,
          style: AppTextStyles.h1.copyWith(height: 32 / 24),
        ),
        const SizedBox(height: 4),
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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
              _stat('BHK', listing.meta.split(' ').first),
              const SizedBox(width: 8),
              _stat('Baths', listing.baths),
              const SizedBox(width: 8),
              _stat('Sq ft', listing.sqft),
              const SizedBox(width: 8),
              _stat('Furnishing', listing.furnishing),
            ],
          ),
        ),
      ],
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
}
