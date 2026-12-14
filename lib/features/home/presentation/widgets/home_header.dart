import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.selectedCity,
    required this.hasUnreadNotifications,
    required this.onNotificationTap,
    required this.isAndroid,
  });

  final String selectedCity;
  final bool hasUnreadNotifications;
  final VoidCallback onNotificationTap;
  final bool isAndroid;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      selectedCity,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.muted14,
                    ),
                    Icon(
                      isAndroid ? Icons.keyboard_arrow_down : Icons.chevron_right,
                      size: isAndroid ? 18 : 14,
                      color: isAndroid ? AppColors.ink : AppColors.muted,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  AppStrings.findYourHome,
                  style: AppTextStyles.h1.copyWith(height: 28.8 / 24),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onNotificationTap,
            child: Stack(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(Icons.notifications_none, size: 20),
                ),
                if (hasUnreadNotifications)
                  const Positioned(
                    top: 6,
                    right: 8,
                    child: CircleAvatar(
                      radius: 4,
                      backgroundColor: AppColors.badge,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
