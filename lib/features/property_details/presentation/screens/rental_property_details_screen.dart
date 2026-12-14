import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/features/property_details/presentation/widgets/property_details_body.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

class RentalPropertyDetailsScreen extends StatelessWidget {
  const RentalPropertyDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final id = GoRouterState.of(context).pathParameters['id'] ?? '1';
    return PropertyDetailsBody(listing: listingById(id));
  }
}
