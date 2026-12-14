import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';

class PropertyMapMarker extends StatelessWidget {
  const PropertyMapMarker({
    super.key,
    required this.priceLabel,
    this.isSelected = false,
    this.onTap,
  });

  final String priceLabel;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.surface : AppColors.ink,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: isSelected ? Border.all(color: AppColors.ink, width: 2) : null,
          boxShadow: const [
            BoxShadow(
              color: Color(0x22000000),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          priceLabel,
          style: AppTextStyles.medium14.copyWith(
            color: isSelected ? AppColors.ink : AppColors.surface,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
