import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';
import 'package:kiraya_central/shared/widgets/app_empty_state.dart';

class AppErrorWidget extends StatelessWidget {
  const AppErrorWidget({
    super.key,
    this.title = AppStrings.somethingWentWrong,
    this.subtitle = AppStrings.couldNotLoadPage,
    this.actionLabel = AppStrings.retry,
    required this.onRetry,
  });

  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: Icons.error_outline,
      title: title,
      subtitle: subtitle,
      actionLabel: actionLabel,
      onAction: onRetry,
    );
  }
}

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({
    super.key,
    required this.onRetry,
  });

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.errorSurface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.errorBorder),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off, size: 20, color: AppColors.error),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.noInternetConnection,
                  style: AppTextStyles.medium14.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  AppStrings.checkConnectionTryAgain,
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: onRetry,
            child: Text(
              AppStrings.retry,
              style: AppTextStyles.medium14.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
