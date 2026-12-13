import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/search/presentation/controllers/property_search_controller.dart';
import 'package:kiraya_central/shared/widgets/app_text_field.dart';

class PropertySearchScreen extends StatelessWidget {
  const PropertySearchScreen({super.key});

  static const _recent = PropertySearchController.defaultRecentSearches;
  static const _localities = PropertySearchController.popularLocalities;

  @override
  Widget build(BuildContext context) {
    final search = findOrPutController(
      () => PropertySearchController(initialRecent: _recent),
    );
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Text('Search', style: AppTextStyles.display),
            const SizedBox(height: 16),
            AppTextField(
              hint: 'Search locality, landmark…',
              prefixIcon: Icons.search,
              readOnly: true,
              onTap: () => context.push(RoutePaths.searchResults),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: () {
                  search.toggleRentFilter();
                  context.push(RoutePaths.searchResults);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.muted,
                  side: const BorderSide(color: AppColors.border),
                  backgroundColor: AppColors.surface,
                  shape: const StadiumBorder(),
                ),
                icon: const Icon(Icons.tune, size: 16),
                label: const Text('Filters'),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Text(
                  'Recent searches',
                  style:
                      AppTextStyles.medium14.copyWith(fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: search.clearRecentSearches,
                  child: Text('Clear', style: AppTextStyles.caption),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Obx(() {
              final recent = search.recentSearches;
              if (recent.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text('No recent searches', style: AppTextStyles.muted14),
                );
              }
              return Column(
                children: [
                  for (final item in recent)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.search,
                        size: 16,
                        color: AppColors.muted,
                      ),
                      title: Text(item, style: AppTextStyles.body14),
                      trailing: const Icon(
                        Icons.chevron_right,
                        size: 16,
                        color: AppColors.muted,
                      ),
                      onTap: () {
                        search.applySearch(item);
                        context.push(RoutePaths.searchResults);
                      },
                    ),
                ],
              );
            }),
            const SizedBox(height: 8),
            Text(
              'Popular localities',
              style: AppTextStyles.medium14.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final place in _localities)
                  ActionChip(
                    label: Text(place, style: AppTextStyles.muted14),
                    backgroundColor: AppColors.surface,
                    side: const BorderSide(color: AppColors.border),
                    shape: const StadiumBorder(),
                    onPressed: () {
                      search.selectLocality(place);
                      context.push(RoutePaths.searchResults);
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
