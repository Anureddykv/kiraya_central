import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';

class PropertyCategoryList extends StatelessWidget {
  const PropertyCategoryList({
    super.key,
    required categories,
    required this.selectedCategory,
    required this.onSelect,
    required this.isAndroid,
  }) : _categories = categories;

  final List<String> _categories;
  final String selectedCategory;
  final ValueChanged<String> onSelect;
  final bool isAndroid;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (final chip in _categories)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(chip),
                selected: selectedCategory == chip,
                onSelected: (_) => onSelect(chip),
                selectedColor: isAndroid ? AppColors.photoFallback : AppColors.ink,
                backgroundColor: AppColors.surface,
                checkmarkColor: AppColors.ink,
                labelStyle: AppTextStyles.medium14.copyWith(
                  color: selectedCategory == chip
                      ? (isAndroid ? AppColors.ink : AppColors.surface)
                      : AppColors.muted,
                ),
                shape: StadiumBorder(
                  side: BorderSide(
                    color: selectedCategory == chip
                        ? (isAndroid ? AppColors.ink : AppColors.border)
                        : AppColors.border,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
