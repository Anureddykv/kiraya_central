import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:kiraya_central/features/profile/data/models/profile_models.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/features/profile/presentation/widgets/account_settings_section.dart';
import 'package:kiraya_central/features/profile/presentation/widgets/contact_sheet.dart';
import 'package:kiraya_central/features/profile/presentation/widgets/logout_dialog.dart';
import 'package:kiraya_central/shared/widgets/app_bottom_navigation.dart';
import 'package:kiraya_central/shared/widgets/app_network_image.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = findOrPutController(() => ProfileController());
    final auth = findOrPutController(() => AuthController());

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: const AppBottomNavigation(current: AppTab.profile),
      body: SafeArea(
        child: Obx(() {
          final me = profile.profile.value;
          final user = auth.currentUser.value;
          final name = (me?.name.isNotEmpty == true ? me?.name : user?.name) ?? 'Kiraya User';
          final phone = (me?.phone.isNotEmpty == true ? me?.phone : user?.phone) ?? '';

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.photoFallback,
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : 'K',
                      style: AppTextStyles.h1.copyWith(color: AppColors.ink),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: AppTextStyles.h2),
                        const SizedBox(height: 2),
                        Text(phone.isEmpty ? 'No phone added' : phone, style: AppTextStyles.muted14),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => _showEditProfile(context, profile),
                          child: Text(
                            'Edit profile',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.ink,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              AccountSettingsSection(
                title: AppStrings.myListings,
                children: [
                  if (profile.myListings.isEmpty)
                    _empty(
                      profile,
                      'You have not posted any listings yet. Post one to reach tenants directly.',
                    ),
                  for (final listing in profile.myListings)
                    _listingRow(context, profile, listing),
                ],
              ),
              const SizedBox(height: 24),
              AccountSettingsSection(
                title: AppStrings.visitRequests,
                children: [
                  if (profile.visitRequests.isEmpty)
                    _empty(profile, 'Nobody has asked to visit your listings yet.'),
                  for (final visit in profile.visitRequests)
                    _visit(
                      visit.title,
                      [
                        '${visit.name} · ${visit.phone}',
                        if (visit.when.isNotEmpty) visit.when,
                      ].join('\n'),
                      visit.status,
                    ),
                ],
              ),
              const SizedBox(height: 24),
              AccountSettingsSection(
                title: '',
                children: [
                  ProfileMenuItem(
                    label: AppStrings.managedProperties,
                    onTap: () => context.push(RoutePaths.managedProperties),
                  ),
                ],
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
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: () async {
                    final confirmed = await showLogoutConfirmDialog(context);
                    if (confirmed && context.mounted) {
                      auth.logout();
                      context.go(RoutePaths.guestProfile);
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
              const SizedBox(height: 24),
              Center(
                child: Text(
                  'Kiraya Central v1.0.0 (Build 1)',
                  style: AppTextStyles.caption.copyWith(color: AppColors.muted),
                ),
              ),
              const SizedBox(height: 16),
            ],
          );
        }),
      ),
    );
  }

  Widget _empty(ProfileController profile, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Text(text, style: AppTextStyles.muted14),
    );
  }

  Widget _listingRow(BuildContext context, ProfileController profile, MyListing listing) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: AppNetworkImage(
              imageUrl: listing.image,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(listing.priceLabel, style: AppTextStyles.medium14.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(listing.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.body14),
                const SizedBox(height: 2),
                Text(listing.badge, style: AppTextStyles.caption),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: AppColors.muted),
            onSelected: (action) async {
              if (action == 'delete') {
                final err = await profile.deleteListing(listing);
                if (context.mounted && err != null) {
                  showTopNotification(context, err);
                }
              } else if (action == 'view') {
                context.push(listing.isSale ? '/property/sale/${listing.id}' : '/property/rent/${listing.id}');
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'view', child: Text('View')),
              PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _visit(String title, String subtitle, String status) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.medium14.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(subtitle, style: AppTextStyles.muted14),
              ],
            ),
          ),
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

  void _showEditProfile(BuildContext context, ProfileController profile) {
    final user = Get.find<AuthController>().currentUser.value;
    final first = TextEditingController(text: user?.name.split(' ').first ?? '');
    final last = TextEditingController(text: user?.name.split(' ').skip(1).join(' ') ?? '');
    final phone = TextEditingController(text: user?.phone ?? '');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 20, 16, MediaQuery.of(sheetContext).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Edit profile', style: AppTextStyles.h2),
              const SizedBox(height: 16),
              AppTextField(
                label: 'First name',
                initialValue: first.text,
                onChanged: (v) => first.text = v,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Last name',
                initialValue: last.text,
                onChanged: (v) => last.text = v,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Phone',
                initialValue: phone.text,
                keyboardType: TextInputType.phone,
                onChanged: (v) => phone.text = v,
              ),
              const SizedBox(height: 24),
              AppButton(
                label: 'Save profile',
                onPressed: () async {
                  final err = await profile.saveProfile(
                    firstName: first.text,
                    lastName: last.text,
                    phone: phone.text,
                  );
                  if (sheetContext.mounted) {
                    Navigator.of(sheetContext).pop();
                    if (err != null) {
                      showTopNotification(sheetContext, err);
                    }
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
