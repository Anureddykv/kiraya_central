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
import 'package:kiraya_central/features/profile/presentation/widgets/contact_sheet.dart';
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
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
          children: [
            Text(
              AppStrings.profile,
              style: AppTextStyles.display.copyWith(fontSize: 24),
            ),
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
                  Text(AppStrings.signInPrompt, style: AppTextStyles.muted14),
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
              title: 'Settings',
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      Text('Notifications', style: AppTextStyles.body14),
                      const Spacer(),
                      Obx(
                        () => Switch(
                          value: profile.notificationsEnabled.value,
                          onChanged: profile.toggleNotifications,
                          activeThumbColor: AppColors.surface,
                          activeTrackColor: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.border),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Text('Language', style: AppTextStyles.body14),
                      const Spacer(),
                      Text(profile.language.value, style: AppTextStyles.muted14),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.border),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      Text('Prototype platform', style: AppTextStyles.body14),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GestureDetector(
                              onTap: () => profile.setPrototypePlatform('ios'),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: profile.isIosPlatform ? AppColors.ink : Colors.transparent,
                                  borderRadius: BorderRadius.circular(AppRadius.full),
                                ),
                                child: Text(
                                  'IOS',
                                  style: AppTextStyles.caption.copyWith(
                                    color: profile.isIosPlatform ? AppColors.surface : AppColors.ink,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => profile.setPrototypePlatform('android'),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: profile.isAndroidPlatform ? AppColors.ink : Colors.transparent,
                                  borderRadius: BorderRadius.circular(AppRadius.full),
                                ),
                                child: Text(
                                  'ANDROID',
                                  style: AppTextStyles.caption.copyWith(
                                    color: profile.isAndroidPlatform ? AppColors.surface : AppColors.ink,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            AccountSettingsSection(
              title: '',
              children: [
                ProfileMenuItem(
                  label: AppStrings.helpAndContact,
                  onTap: () => showContactSheet(context),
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
    );
  }
}
