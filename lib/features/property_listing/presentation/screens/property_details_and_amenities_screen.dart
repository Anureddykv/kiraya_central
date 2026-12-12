import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/features/property_listing/presentation/widgets/listing_wizard_scaffold.dart';
import 'package:kiraya_central/shared/widgets/app_text_field.dart';

class PropertyDetailsAndAmenitiesScreen extends StatefulWidget {
  const PropertyDetailsAndAmenitiesScreen({super.key});

  @override
  State<PropertyDetailsAndAmenitiesScreen> createState() =>
      _PropertyDetailsAndAmenitiesScreenState();
}

class _PropertyDetailsAndAmenitiesScreenState
    extends State<PropertyDetailsAndAmenitiesScreen> {
  String furnishing = 'Semi';
  final selected = <String>{'Parking', 'Lift'};

  @override
  Widget build(BuildContext context) {
    const amenities = [
      'Parking',
      'Lift',
      'Security',
      'Power Backup',
      'Gym',
      'Pool',
      'AC',
      'Water Supply',
    ];
    return ListingWizardScaffold(
      step: 4,
      stepLabel: 'Details',
      title: 'Details & amenities',
      onContinue: () => context.push(RoutePaths.listingPhotos),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Furnishing', style: AppTextStyles.medium14),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final f in ['Furnished', 'Semi', 'Unfurnished']) ...[
                Expanded(
                  child: SelectChip(
                    label: f,
                    selected: furnishing == f,
                    onTap: () => setState(() => furnishing = f),
                  ),
                ),
                if (f != 'Unfurnished') const SizedBox(width: 8),
              ],
            ],
          ),
          const SizedBox(height: 20),
          const AppTextField(
            label: 'Description',
            hint: "Describe the property, neighbourhood, what's nearby",
            maxLines: 4,
          ),
          const SizedBox(height: 20),
          Text('Amenities', style: AppTextStyles.medium14),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in amenities)
                SelectChip(
                  label: a,
                  selected: selected.contains(a),
                  onTap: () => setState(() {
                    if (!selected.add(a)) selected.remove(a);
                  }),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
