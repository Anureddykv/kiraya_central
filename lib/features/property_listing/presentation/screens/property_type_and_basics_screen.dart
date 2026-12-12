import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/features/property_listing/presentation/widgets/listing_wizard_scaffold.dart';

class PropertyTypeAndBasicsScreen extends StatefulWidget {
  const PropertyTypeAndBasicsScreen({super.key});

  @override
  State<PropertyTypeAndBasicsScreen> createState() =>
      _PropertyTypeAndBasicsScreenState();
}

class _PropertyTypeAndBasicsScreenState
    extends State<PropertyTypeAndBasicsScreen> {
  String listing = 'For rent';
  String type = 'Apartment';
  String bhk = '3';

  @override
  Widget build(BuildContext context) {
    return ListingWizardScaffold(
      step: 1,
      stepLabel: 'Type & basics',
      title: 'Type & basics',
      onContinue: () => context.push(RoutePaths.listingLocation),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Listing type', style: AppTextStyles.medium14),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: SelectChip(
                  label: 'For rent',
                  selected: listing == 'For rent',
                  onTap: () => setState(() => listing = 'For rent'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SelectChip(
                  label: 'For sale',
                  selected: listing == 'For sale',
                  onTap: () => setState(() => listing = 'For sale'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Property type', style: AppTextStyles.medium14),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in [
                'Apartment',
                'Villa',
                'Penthouse',
                'House',
                'Plot',
              ])
                SelectChip(
                  label: t,
                  selected: type == t,
                  onTap: () => setState(() => type = t),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text('BHK', style: AppTextStyles.medium14),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final n in ['1', '2', '3', '4', '5+']) ...[
                Expanded(
                  child: SelectChip(
                    label: n,
                    selected: bhk == n,
                    onTap: () => setState(() => bhk = n),
                  ),
                ),
                if (n != '5+') const SizedBox(width: 8),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
