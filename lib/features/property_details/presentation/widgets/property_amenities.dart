import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';

class PropertyAmenities extends StatelessWidget {
  const PropertyAmenities({
    super.key,
    required this.amenities,
    required this.isExpanded,
    required this.onToggleExpand,
    this.showExpandButton = false,
  });

  final List<String> amenities;
  final bool isExpanded;
  final VoidCallback onToggleExpand;
  final bool showExpandButton;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final a in amenities)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.photoFallback,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(a, style: AppTextStyles.caption),
              ),
          ],
        ),
        if (showExpandButton)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: GestureDetector(
              onTap: onToggleExpand,
              child: Text(
                isExpanded ? 'Show fewer' : 'Show all 12',
                style: AppTextStyles.medium14,
              ),
            ),
          ),
      ],
    );
  }
}
