import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';

enum AppTab { home, search, saved, profile }

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({
    super.key,
    required this.current,
    this.onSelected,
  });

  final AppTab current;
  final ValueChanged<AppTab>? onSelected;

  @override
  Widget build(BuildContext context) {
    final profile = findOrPutController(() => ProfileController());

    return Obx(() {
      final isAndroid = profile.isAndroidPlatform;
      return Material(
        color: const Color(0xF2FFFFFF),
        child: Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(8, 8, 8, isAndroid ? 6 : 8),
              child: Row(
                children: [
                  _item(
                    context,
                    tab: AppTab.home,
                    icon: Icons.home_outlined,
                    selectedIcon: Icons.home_filled,
                    label: AppStrings.home,
                    isAndroid: isAndroid,
                  ),
                  _item(
                    context,
                    tab: AppTab.search,
                    icon: Icons.search,
                    selectedIcon: Icons.search,
                    label: AppStrings.search,
                    isAndroid: isAndroid,
                  ),
                  if (!isAndroid)
                    Expanded(
                      child: InkWell(
                        onTap: () => context.push(RoutePaths.listingType),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 48,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: AppColors.ink,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.full),
                                ),
                                child: const Icon(
                                  Icons.add,
                                  size: 18,
                                  color: AppColors.surface,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                AppStrings.post,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.tab
                                    .copyWith(color: AppColors.ink),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  _item(
                    context,
                    tab: AppTab.saved,
                    icon: Icons.favorite_border,
                    selectedIcon: Icons.favorite,
                    label: AppStrings.saved,
                    isAndroid: isAndroid,
                  ),
                  _item(
                    context,
                    tab: AppTab.profile,
                    icon: Icons.person_outline,
                    selectedIcon: Icons.person,
                    label: AppStrings.profile,
                    isAndroid: isAndroid,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _item(
    BuildContext context, {
    required AppTab tab,
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    required bool isAndroid,
  }) {
    final selected = current == tab;
    final color = selected ? AppColors.ink : AppColors.muted;
    return Expanded(
      child: InkWell(
        onTap: () {
          if (onSelected != null) {
            onSelected!(tab);
            return;
          }
          switch (tab) {
            case AppTab.home:
              context.go(RoutePaths.home);
            case AppTab.search:
              context.go(RoutePaths.search);
            case AppTab.saved:
              context.go(RoutePaths.saved);
            case AppTab.profile:
              context.go(RoutePaths.userProfile);
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isAndroid)
                Container(
                  width: 56,
                  height: 30,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.photoFallback
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Icon(
                    selected ? selectedIcon : icon,
                    size: 22,
                    color: color,
                  ),
                )
              else
                Icon(selected ? selectedIcon : icon, size: 24, color: color),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.tab.copyWith(
                  color: color,
                  fontWeight:
                      selected && isAndroid ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PlatformPostFab extends StatelessWidget {
  const PlatformPostFab({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = findOrPutController(() => ProfileController());
    return Obx(() {
      if (!profile.isAndroidPlatform) {
        return const SizedBox.shrink();
      }
      final currentPath = GoRouter.of(context).state.uri.path;
      if (currentPath.contains('/profile') ||
          currentPath.contains('/saved') ||
          currentPath.contains('/listing/') ||
          currentPath.contains('/services') ||
          currentPath.contains('/property/') ||
          currentPath.contains('/managed') ||
          currentPath.contains('/rent-estimate') ||
          currentPath.contains('/papers/') ||
          currentPath.contains('/reports/')) {
        return const SizedBox.shrink();
      }
      return FloatingActionButton.extended(
        onPressed: () => context.push(RoutePaths.listingType),
        backgroundColor: AppColors.ink,
        foregroundColor: AppColors.surface,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        icon: const Icon(Icons.add, size: 20),
        label: Text(
          AppStrings.post,
          style: AppTextStyles.medium14.copyWith(
            color: AppColors.surface,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    });
  }
}
