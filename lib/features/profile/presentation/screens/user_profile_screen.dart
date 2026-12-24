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
import 'package:kiraya_central/features/profile/presentation/screens/guest_profile_screen.dart';
import 'package:kiraya_central/features/property_listing/presentation/controllers/property_listing_controller.dart';
import 'package:kiraya_central/shared/widgets/app_error_widget.dart';
import 'package:kiraya_central/shared/widgets/app_top_notification.dart';
import 'package:kiraya_central/shared/widgets/contact_details_sheet.dart';
import 'package:kiraya_central/core/services/website_links.dart';
import 'package:kiraya_central/features/profile/presentation/widgets/account_settings_section.dart';
import 'package:kiraya_central/features/profile/presentation/widgets/contact_sheet.dart';
import 'package:kiraya_central/features/profile/presentation/widgets/profile_header.dart';
import 'package:kiraya_central/features/profile/presentation/widgets/profile_menu_item.dart';
import 'package:kiraya_central/shared/widgets/app_dialog.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = findOrPutController(() => AuthController());
    final profile = findOrPutController(() => ProfileController());

    return Obx(() {
      final user = auth.currentUser.value;
      if (!auth.isLoggedIn.value || user == null) {
        return const GuestProfileScreen(standalone: false);
      }
      return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: profile.load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
            children: [
              Text(AppStrings.profile,
                  style: AppTextStyles.display.copyWith(fontSize: 24)),
              const SizedBox(height: 16),
              ProfileHeader(
                title: user.name,
                subtitle: [
                  if (user.phone.isNotEmpty) user.phone,
                  ?user.email,
                ].join(' · '),
                initial: user.initial,
                onEdit: profile.profile.value == null
                    ? null
                    : () => _editProfile(context, profile),
              ),
              if (profile.hasError.value) ...[
                const SizedBox(height: 16),
                OfflineBanner(onRetry: profile.load),
              ],
              const SizedBox(height: 24),
              Row(
                children: [
                  Text(AppStrings.myListings, style: AppTextStyles.h3),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => context.push(RoutePaths.listingType),
                    child: Text(AppStrings.postNew, style: AppTextStyles.muted14),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              AccountSettingsSection(
                title: '',
                children: [
                  if (profile.myListings.isEmpty)
                    _empty(profile, 'You have not posted a listing yet.'),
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
                 // const Divider(height: 1, color: AppColors.border),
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
                 // const Divider(height: 1, color: AppColors.border),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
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
                    label: AppStrings.managedProperties,
                    onTap: () => context.push(RoutePaths.managedProperties),
                  ),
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
          ),
        ),
      ),
    );
    });
  }

  static Future<void> _editProfile(
    BuildContext context,
    ProfileController profile,
  ) async {
    final me = profile.profile.value!;
    final saved = await showDetailsSheet(
      context,
      title: 'Edit profile',
      submitLabel: 'Save',
      fields: [
        DetailsField('First name', value: me.firstName),
        DetailsField('Last name', value: me.lastName),
        DetailsField('Phone', value: me.phone, isPhone: true, optional: true),
      ],
      onSubmit: (v) =>
          profile.saveProfile(firstName: v[0], lastName: v[1], phone: v[2]),
    );
    if (saved && context.mounted) showTopNotification(context, 'Profile saved');
  }

  static Widget _empty(ProfileController profile, String text) => Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          profile.isLoading.value ? 'Loading…' : text,
          style: AppTextStyles.muted14,
        ),
      );

  static Future<void> _pay(BuildContext context, MyListing listing) async {
    final result = await findOrPutController(() => PropertyListingController())
        .payFee(listing.type, listing.id);
    if (context.mounted) {
      showTopNotification(context, result.message, isError: !result.paid);
    }
  }

  static Future<void> _edit(BuildContext context, MyListing listing) async {
    final form = findOrPutController(() => PropertyListingController());
    final problem = await form.startEditing(listing.type, listing.id);
    if (!context.mounted) return;
    if (problem != null) {
      showTopError(context, problem);
    } else if (GoRouter.of(context).state.uri.path == RoutePaths.userProfile) {
      context.push(RoutePaths.listingType);
    } else {
      // They went somewhere else while it loaded.
      form.stopEditing();
    }
  }

  static Future<void> _delete(
    BuildContext context,
    ProfileController profile,
    MyListing listing,
  ) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Delete this listing?'),
        content: Text(
          '"${listing.title}" and its photos are removed for good.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (sure != true) return;
    final problem = await profile.deleteListing(listing);
    if (!context.mounted) return;
    problem == null
        ? showTopNotification(context, 'Listing deleted')
        : showTopError(context, problem);
  }

  /// Tapping opens a live listing, or pays for one that waits on its fee.
  static Widget _listingRow(
    BuildContext context,
    ProfileController profile,
    MyListing listing,
  ) {
    final opening =
        findOrPutController(() => PropertyListingController()).opening.value;
    final open = listing.isLive
        ? () => context.push(
              '/property/${listing.type == 'sell' ? 'sale' : 'rent'}/${listing.id}',
            )
        : listing.awaitingPayment
            ? () => _pay(context, listing)
            : null;
    return InkWell(
      onTap: open,
      child: Padding(
        padding: const EdgeInsets.only(left: 17),
        child: Row(
          children: [
            Expanded(
              child: Text(
                listing.title,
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
                listing.status,
                style: AppTextStyles.caption.copyWith(
                  color: listing.isLive ? AppColors.success : AppColors.muted,
                ),
              ),
            ),
            if (opening == '${listing.type}-${listing.id}')
              const SizedBox(
                width: 48,
                height: 48,
                child: Center(
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              )
            else
              PopupMenuButton<VoidCallback>(
                tooltip: 'Options',
                enabled: opening == null,
                icon: const Icon(Icons.more_vert, size: 18, color: AppColors.muted),
                onSelected: (run) => run(),
                itemBuilder: (_) => [
                  if (open != null)
                    PopupMenuItem(
                      value: open,
                      child: Text(listing.isLive ? 'View' : 'Pay to publish'),
                    ),
                  PopupMenuItem(
                    value: () => _edit(context, listing),
                    child: const Text('Edit'),
                  ),
                  PopupMenuItem(
                    value: () => context.push(RoutePaths.papersOf(listing.type, listing.id)),
                    child: const Text('Reports & documents'),
                  ),
                  PopupMenuItem(
                    value: () => _delete(context, profile, listing),
                    child: const Text('Delete'),
                  ),
                ],
              ),
          ],
        ),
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
                  maxLines: 2,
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
}
