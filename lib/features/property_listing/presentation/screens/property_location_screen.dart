import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/property_listing/presentation/controllers/property_listing_controller.dart';
import 'package:kiraya_central/features/property_listing/presentation/widgets/listing_wizard_scaffold.dart';
import 'package:kiraya_central/shared/widgets/app_text_field.dart';

class PropertyLocationScreen extends StatelessWidget {
  const PropertyLocationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = findOrPutController(() => PropertyListingController());
    return ListingWizardScaffold(
      step: 2,
      stepLabel: 'Location',
      title: 'Location',
      onContinue: () {
        controller.setStep(3);
        context.push(RoutePaths.listingPrice);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            label: 'City',
            hint: 'Hyderabad',
            initialValue: controller.draft.value.city,
            readOnly: true,
          ),
          const SizedBox(height: 20),
          AppTextField(
            label: 'Locality',
            hint: 'e.g. Kondapur, Gachibowli',
            initialValue: controller.draft.value.locality,
            onChanged: controller.setLocality,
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
