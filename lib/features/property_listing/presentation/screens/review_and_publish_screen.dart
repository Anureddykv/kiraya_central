import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/features/property_listing/presentation/widgets/listing_wizard_scaffold.dart';
import 'package:kiraya_central/shared/widgets/app_text_field.dart';

class ReviewAndPublishScreen extends StatelessWidget {
  const ReviewAndPublishScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListingWizardScaffold(
      step: 6,
      stepLabel: 'Review',
      title: 'Review & publish',
      continueLabel: 'Publish listing',
      onContinue: () => context.go(RoutePaths.listingSubmitted),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.border),
            ),
            child: const Column(
              children: [
                _Row('Type', 'For rent'),
                _Row('Property', '—'),
                _Row('BHK', '—'),
                _Row('City', 'Hyderabad'),
                _Row('Locality', '—'),
                _Row('Price', '—'),
                _Row('Photos', '0'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.photoFallback,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pricing', style: AppTextStyles.body14),
                const SizedBox(height: 4),
                Text(
                  'First listing free · Additional listings ₹250 each',
                  style: AppTextStyles.muted14,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const AppTextField(label: 'Your name', hint: 'Full name'),
          const SizedBox(height: 12),
          const AppTextField(label: 'Phone', hint: '+91 98765 43210'),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTextStyles.muted14)),
          Text(value, style: AppTextStyles.medium14),
        ],
      ),
    );
  }
}
