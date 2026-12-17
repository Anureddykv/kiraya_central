import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/features/profile/presentation/widgets/account_settings_section.dart';
import 'package:kiraya_central/features/profile/presentation/widgets/profile_header.dart';
import 'package:kiraya_central/features/profile/presentation/widgets/profile_menu_item.dart';
import 'package:kiraya_central/shared/widgets/app_dialog.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = findOrPutController(() => AuthController());
    final profile = findOrPutController(() => ProfileController());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Obx(() {
          final user = auth.currentUser.value;
          final displayName = user?.name ?? 'Raju';
          final displayPhone = user?.phone ?? '+91 98765 43210';
          final initial = user?.initial ?? 'R';

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
            children: [
              Text(
                AppStrings.profile,
                style: AppTextStyles.display.copyWith(fontSize: 24),
              ),
              const SizedBox(height: 16),
              ProfileHeader(
                title: displayName,
                subtitle: displayPhone,
                initial: initial,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Text(AppStrings.myListings, style: AppTextStyles.h3),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => context.push(RoutePaths.listingType),
                    child: Text(
                      AppStrings.postNew,
                      style: AppTextStyles.muted14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              AccountSettingsSection(
                title: '',
                children: [
                  for (var i = 0; i < profile.myListings.length; i++)
                    _statusRow(
                      profile.myListings[i].title,
                      profile.myListings[i].status,
                      profile.myListings[i].isLive
                          ? AppColors.success
                          : AppColors.muted,
                    ),
                ],
              ),
              const SizedBox(height: 24),
              AccountSettingsSection(
                title: AppStrings.visitRequests,
                children: [
                  for (var i = 0; i < profile.visitRequests.length; i++)
                    _visit(
                      profile.visitRequests[i].title,
                      profile.visitRequests[i].when,
                      profile.visitRequests[i].status,
                    ),
                ],
              ),
              const SizedBox(height: 24),
              AccountSettingsSection(
                title: AppStrings.settings,
                children: [
                  ProfileMenuItem(
                    label: AppStrings.notifications,
                    trailing: Switch(
                      value: profile.notificationsEnabled.value,
                      onChanged: profile.toggleNotifications,
                      activeThumbColor: AppColors.surface,
                      activeTrackColor: AppColors.ink,
                    ),
                  ),
                  ProfileMenuItem(
                    label: AppStrings.language,
                    trailing: Text(
                      profile.language.value,
                      style: AppTextStyles.muted14,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            AppStrings.prototypePlatform,
                            style: AppTextStyles.body14,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: AppColors.photoFallback,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: Row(
                            children: [
                              _mini(
                                'IOS',
                                profile.prototypePlatform.value == 'ios',
                                () => profile.setPrototypePlatform('ios'),
                              ),
                              _mini(
                                'ANDROID',
                                profile.prototypePlatform.value == 'android',
                                () => profile.setPrototypePlatform('android'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AccountSettingsSection(
                title: '',
                children: [
                  ProfileMenuItem(
                    label: AppStrings.helpAndContact,
                    onTap: () {},
                  ),
                  ProfileMenuItem(label: AppStrings.termsOfUse, onTap: () {}),
                  ProfileMenuItem(
                    label: AppStrings.privacyPolicy,
                    onTap: () {},
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: () async {
                    final confirmed = await showLogoutConfirmDialog(context);
                    if (confirmed && context.mounted) {
                      await auth.logout();
                      if (context.mounted) context.go(RoutePaths.login);
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                  child: Text(
                    AppStrings.logout,
                    style: AppTextStyles.medium14.copyWith(
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  static Widget _statusRow(String title, String status, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 15),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body14,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.photoFallback,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Text(
              status,
              style: AppTextStyles.caption.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _visit(String title, String when, String status) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body14,
                ),
                Text(
                  when,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.photoFallback,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Text(status, style: AppTextStyles.caption),
          ),
        ],
      ),
    );
  }

  static Widget _mini(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x14101828),
                    blurRadius: 1,
                    offset: Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: selected ? AppColors.ink : AppColors.muted,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
