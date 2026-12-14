import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/features/property_listing/presentation/widgets/listing_wizard_scaffold.dart';

class AmenitiesSelector extends StatelessWidget {
  const AmenitiesSelector({
    super.key,
    required this.amenities,
    required this.selectedAmenities,
    required this.onToggle,
  });

  final List<String> amenities;
  final Set<String> selectedAmenities;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 10,
      children: [
        for (final item in amenities)
          SelectChip(
            label: item,
            selected: selectedAmenities.contains(item),
            onTap: () => onToggle(item),
            isPill: true,
          ),
      ],
    );
  }
}
