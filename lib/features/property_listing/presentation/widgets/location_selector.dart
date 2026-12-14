import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/shared/widgets/app_text_field.dart';

class LocationSelector extends StatelessWidget {
  const LocationSelector({
    super.key,
    required this.locality,
    required this.city,
    required this.onLocalityChanged,
    required this.onCityChanged,
  });

  final String locality;
  final String city;
  final ValueChanged<String> onLocalityChanged;
  final ValueChanged<String> onCityChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Locality / Society', style: AppTextStyles.medium14),
        const SizedBox(height: 8),
        AppTextField(
          hint: 'e.g. Gachibowli, My Home Bhooja',
          initialValue: locality,
          onChanged: onLocalityChanged,
        ),
        const SizedBox(height: 20),
        Text('City', style: AppTextStyles.medium14),
        const SizedBox(height: 8),
        AppTextField(
          hint: 'e.g. Hyderabad',
          initialValue: city,
          onChanged: onCityChanged,
        ),
      ],
    );
  }
}
