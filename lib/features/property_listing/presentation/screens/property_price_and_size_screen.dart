import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/features/property_listing/presentation/widgets/listing_wizard_scaffold.dart';
import 'package:kiraya_central/shared/widgets/app_text_field.dart';

class PropertyPriceAndSizeScreen extends StatelessWidget {
  const PropertyPriceAndSizeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListingWizardScaffold(
      step: 3,
      stepLabel: 'Price & size',
      title: 'Price & size',
      onContinue: () => context.push(RoutePaths.listingDetails),
      child: const Column(
        children: [
          AppTextField(
            label: 'Monthly rent (₹)',
            hint: '30000',
            keyboardType: TextInputType.number,
          ),
          SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: 'Area (sq ft)',
                  hint: '1500',
                  keyboardType: TextInputType.number,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: AppTextField(label: 'Bathrooms', hint: 'Select'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
