import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';

class SearchFilterChips extends StatelessWidget {
  const SearchFilterChips({
    super.key,
    required this.localities,
    required this.onSelect,
  });

  final List<String> localities;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final place in localities)
          ActionChip(
            label: Text(place, style: AppTextStyles.muted14),
            backgroundColor: AppColors.surface,
            side: const BorderSide(color: AppColors.border),
            shape: const StadiumBorder(),
            onPressed: () => onSelect(place),
          ),
      ],
    );
  }
}
