import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';
import 'package:kiraya_central/shared/widgets/listing_cards.dart';

class FavoritePropertyCard extends StatelessWidget {
  const FavoritePropertyCard({
    super.key,
    required this.listing,
    required this.onTap,
    required this.onToggleSave,
  });

  final DemoListing listing;
  final VoidCallback onTap;
  final VoidCallback onToggleSave;

  @override
  Widget build(BuildContext context) {
    return CompactListingRow(
      listing: listing,
      filledHeart: true,
      onTap: onTap,
    );
  }
}
