import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/shared/widgets/app_text_field.dart';

class PriceInputSection extends StatelessWidget {
  const PriceInputSection({
    super.key,
    required this.priceLabel,
    required this.priceValue,
    required this.onPriceChanged,
    required this.sizeValue,
    required this.onSizeChanged,
  });

  final String priceLabel;
  final String priceValue;
  final ValueChanged<String> onPriceChanged;
  final String sizeValue;
  final ValueChanged<String> onSizeChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(priceLabel, style: AppTextStyles.medium14),
        const SizedBox(height: 8),
        AppTextField(
          hint: 'e.g. 35000',
          initialValue: priceValue,
          onChanged: onPriceChanged,
        ),
        const SizedBox(height: 20),
        Text('Carpet area (sq.ft)', style: AppTextStyles.medium14),
        const SizedBox(height: 8),
        AppTextField(
          hint: 'e.g. 1450',
          initialValue: sizeValue,
          onChanged: onSizeChanged,
        ),
      ],
    );
  }
}
