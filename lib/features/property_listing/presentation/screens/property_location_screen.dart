import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/features/property_listing/presentation/widgets/listing_wizard_scaffold.dart';
import 'package:kiraya_central/shared/widgets/app_text_field.dart';

class PropertyLocationScreen extends StatelessWidget {
  const PropertyLocationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListingWizardScaffold(
      step: 2,
      stepLabel: 'Location',
      title: 'Location',
      onContinue: () => context.push(RoutePaths.listingPrice),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppTextField(label: 'City', hint: 'Hyderabad', readOnly: true),
          const SizedBox(height: 20),
          const AppTextField(
            label: 'Locality',
            hint: 'e.g. Kondapur, Gachibowli',
          ),
          const SizedBox(height: 20),
          Container(
            height: 144,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.photoFallback,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.border),
            ),
            child: Text('Drop a pin on the map', style: AppTextStyles.muted14),
          ),
        ],
      ),
    );
  }
}
