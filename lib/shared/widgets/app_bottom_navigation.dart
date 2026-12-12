import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';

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
    return Material(
      color: const Color(0xF2FFFFFF),
      child: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
        child: Row(
          children: [
            _item(
              context,
              tab: AppTab.home,
              icon: Icons.home_outlined,
              selectedIcon: Icons.home_filled,
              label: 'Home',
            ),
            _item(
              context,
              tab: AppTab.search,
              icon: Icons.search,
              selectedIcon: Icons.search,
              label: 'Search',
            ),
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
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: const Icon(
                          Icons.add,
                          size: 18,
                          color: AppColors.surface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Post',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.tab.copyWith(color: AppColors.ink),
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
              label: 'Saved',
            ),
            _item(
              context,
              tab: AppTab.profile,
              icon: Icons.person_outline,
              selectedIcon: Icons.person,
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(
    BuildContext context, {
    required AppTab tab,
    required IconData icon,
    required IconData selectedIcon,
    required String label,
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
              Icon(selected ? selectedIcon : icon, size: 24, color: color),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.tab.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
