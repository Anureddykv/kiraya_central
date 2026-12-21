import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';

/// The box a place is typed into.
class PropertySearchBar extends StatelessWidget {
  const PropertySearchBar({
    super.key,
    required this.onChanged,
    required this.onSubmitted,
    this.isAndroid = false,
  });

  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final bool isAndroid;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(
        isAndroid ? AppRadius.full : AppRadius.md,
      ),
      borderSide: isAndroid
          ? BorderSide.none
          : const BorderSide(color: AppColors.focusBorder),
    );
    return TextField(
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      maxLength: 80,
      style: AppTextStyles.body14,
      decoration: InputDecoration(
        hintText: AppStrings.searchHint,
        hintStyle: AppTextStyles.muted14,
        counterText: '',
        filled: true,
        fillColor: isAndroid ? AppColors.photoFallback : AppColors.surface,
        prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.muted),
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        enabledBorder: border,
        focusedBorder: border,
      ),
    );
  }
}
