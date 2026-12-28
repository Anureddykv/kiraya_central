import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';

class SearchSuggestionsList extends StatelessWidget {
  const SearchSuggestionsList({
    super.key,
    required this.recentSearches,
    required this.onSelect,
    required this.onClear,
  });

  final List<String> recentSearches;
  final ValueChanged<String> onSelect;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              AppStrings.recentSearches,
              style: AppTextStyles.medium14.copyWith(fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            InkWell(
              onTap: onClear,
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Text(
                  AppStrings.clear,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (recentSearches.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(AppStrings.noRecentSearches, style: AppTextStyles.muted14),
          )
        else
          for (final item in recentSearches)
            InkWell(
              onTap: () => onSelect(item),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Row(
                  children: [
                    const Icon(Icons.search, size: 16, color: AppColors.muted),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(item, style: AppTextStyles.body14),
                    ),
                    const Icon(Icons.chevron_right, size: 16, color: AppColors.muted),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
