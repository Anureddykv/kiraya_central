import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';

class PropertyOverviewSection extends StatelessWidget {
  const PropertyOverviewSection({
    super.key,
    required this.yearBuilt,
    required this.parking,
    required this.possession,
  });

  final String yearBuilt;
  final String parking;
  final String possession;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _kv('Year built', yearBuilt),
        _kv('Parking', parking),
        _kv('Possession', possession),
      ],
    );
  }

  static Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(k, style: AppTextStyles.muted14)),
          Expanded(child: Text(v, style: AppTextStyles.medium14)),
        ],
      ),
    );
  }
}
