import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';
import 'package:kiraya_central/core/services/website_links.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/features/profile/presentation/widgets/account_settings_section.dart';
import 'package:kiraya_central/features/profile/presentation/widgets/profile_menu_item.dart';
import 'package:kiraya_central/shared/widgets/app_bottom_navigation.dart';
import 'package:kiraya_central/shared/widgets/app_button.dart';

class GuestProfileScreen extends StatelessWidget {
  const GuestProfileScreen({super.key, this.standalone = true});

  /// False inside the tab bar, which already draws the navigation.
  final bool standalone;

  @override
  Widget build(BuildContext context) {
    final profile = findOrPutController(() => ProfileController());
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: standalone ? const PlatformPostFab() : null,
      bottomNavigationBar: standalone
          ? const AppBottomNavigation(current: AppTab.profile)
          : null,
      body: SafeArea(
        child: Obx(
          () => ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
            children: [
              Text(AppStrings.profile, style: AppTextStyles.display.copyWith(fontSize: 24)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppStrings.notSignedIn, style: AppTextStyles.h3),
                    const SizedBox(height: 4),
                    Text(
                      AppStrings.signInPrompt,
                      style: AppTextStyles.muted14,
                    ),
                    const SizedBox(height: 16),
                    AppButton(
                      label: AppStrings.signIn,
                      height: 48,
                      onPressed: () => context.push(RoutePaths.login),
                    ),
                  ],
                ),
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
                    trailing: Text(profile.language.value, style: AppTextStyles.body14),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                    onTap: () => openWebsite('/contact'),
                  ),
                  ProfileMenuItem(
                    label: AppStrings.termsOfUse,
                    onTap: () => openWebsite('/terms'),
                  ),
                  ProfileMenuItem(
                    label: AppStrings.privacyPolicy,
                    onTap: () => openWebsite('/privacy'),
                  ),
                ],
              ),
            ],
          ),
        ),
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
