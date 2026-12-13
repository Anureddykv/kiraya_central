import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/property_listing/presentation/controllers/property_listing_controller.dart';
import 'package:kiraya_central/features/property_listing/presentation/widgets/listing_wizard_scaffold.dart';
import 'package:kiraya_central/shared/widgets/app_text_field.dart';

class PropertyPriceAndSizeScreen extends StatelessWidget {
  const PropertyPriceAndSizeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = findOrPutController(() => PropertyListingController());
    final draft = controller.draft.value;
    return ListingWizardScaffold(
      step: 3,
      stepLabel: 'Price & size',
      title: 'Price & size',
      onContinue: () {
        controller.setStep(4);
        context.push(RoutePaths.listingDetails);
      },
      child: Column(
        children: [
          AppTextField(
            label: draft.listingType == 'For rent'
                ? 'Monthly rent (₹)'
                : 'Expected price (₹)',
            hint: '30000',
            initialValue: draft.monthlyRent,
            keyboardType: TextInputType.number,
            onChanged: controller.setMonthlyRent,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: 'Area (sq ft)',
                  hint: '1500',
                  initialValue: draft.areaSqFt,
                  keyboardType: TextInputType.number,
                  onChanged: controller.setAreaSqFt,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppTextField(
                  label: 'Bathrooms',
                  hint: 'Select',
                  initialValue: draft.bathrooms,
                  keyboardType: TextInputType.number,
                  onChanged: controller.setBathrooms,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
