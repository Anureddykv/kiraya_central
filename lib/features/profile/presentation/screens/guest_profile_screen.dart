import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';
import 'package:kiraya_central/core/services/website_links.dart';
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
