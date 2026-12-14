import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';

class PropertySearchBar extends StatelessWidget {
  const PropertySearchBar({
    super.key,
    required this.onTap,
    this.hintText = AppStrings.searchHint,
    this.isAndroid = false,
  });

  final VoidCallback onTap;
  final String hintText;
  final bool isAndroid;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        padding: EdgeInsets.symmetric(horizontal: isAndroid ? 20 : 16),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: isAndroid ? AppColors.photoFallback : AppColors.surface,
          borderRadius: BorderRadius.circular(
            isAndroid ? AppRadius.full : AppRadius.md,
          ),
          border: isAndroid ? null : Border.all(color: AppColors.focusBorder),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, size: 18, color: AppColors.muted),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                hintText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.muted14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
