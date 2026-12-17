import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_dimensions.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.enabled = true,
    this.loading = false,
    this.icon,
    this.height = AppDimensions.buttonHeight,
    this.padding = const EdgeInsets.symmetric(horizontal: 10),
    this.labelStyle,
    this.iconSize = 18,
    this.iconSpacing = 6,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool enabled;
  final bool loading;
  final IconData? icon;
  final double height;
  final EdgeInsetsGeometry padding;
  final TextStyle? labelStyle;
  final double iconSize;
  final double iconSpacing;

  @override
  Widget build(BuildContext context) {
    final isPrimary = variant == AppButtonVariant.primary;
    final isEnabled = enabled && !loading;
    final opacity = isEnabled || loading ? 1.0 : 0.4;
    final effectiveStyle =
        labelStyle ?? (isPrimary ? AppTextStyles.semi16 : AppTextStyles.medium14);

    return Opacity(
      opacity: opacity,
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: Material(
          color: isPrimary ? AppColors.ink : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: InkWell(
            onTap: isEnabled ? onPressed : null,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: isPrimary
                    ? null
                    : Border.all(color: AppColors.border),
              ),
              child: Padding(
                padding: padding,
                child: Center(
                  child: loading
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: isPrimary
                                ? AppColors.surface
                                : AppColors.ink,
                          ),
                        )
                      : FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (icon != null) ...[
                                Icon(
                                  icon,
                                  size: iconSize,
                                  color: isPrimary
                                      ? AppColors.surface
                                      : AppColors.ink,
                                ),
                                SizedBox(width: iconSpacing),
                              ],
                              Text(
                                label,
                                maxLines: 1,
                                style: effectiveStyle,
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum AppButtonVariant { primary, outline }
