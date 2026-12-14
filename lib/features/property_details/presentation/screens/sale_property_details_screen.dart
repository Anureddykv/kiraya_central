import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/features/property_details/presentation/widgets/property_details_body.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

class SalePropertyDetailsScreen extends StatelessWidget {
  const SalePropertyDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PropertyDetailsBody(listing: listingById('sale-1'));
  }
}
