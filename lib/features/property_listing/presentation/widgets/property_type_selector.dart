import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/features/property_listing/presentation/widgets/listing_wizard_scaffold.dart';

class PropertyTypeSelector extends StatelessWidget {
  const PropertyTypeSelector({
    super.key,
    required this.types,
    required this.selectedType,
    required this.onSelect,
  });

  final List<String> types;
  final String selectedType;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final t in types)
          SizedBox(
            width: 156,
            child: SelectChip(
              label: t,
              selected: selectedType == t,
              onTap: () => onSelect(t),
            ),
          ),
      ],
    );
  }
}
