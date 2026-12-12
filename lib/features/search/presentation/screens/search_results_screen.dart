import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';
import 'package:kiraya_central/shared/widgets/app_bottom_navigation.dart';
import 'package:kiraya_central/shared/widgets/listing_cards.dart';

class SearchResultsScreen extends StatelessWidget {
  const SearchResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final listings = demoListings.where((l) => !l.isSale).toList();
    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: const AppBottomNavigation(current: AppTab.search),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Container(
                      height: 44,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.focusBorder),
                      ),
                      child: Text('Hyderabad', style: AppTextStyles.body14),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _iconBtn(Icons.tune),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _pill('Rent ×', selected: true),
                  const SizedBox(width: 8),
                  _pill('Hyderabad ×', selected: true),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '11 homes',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.muted14,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _pill('Newest ↓'),
                  const SizedBox(width: 8),
                  _iconBtn(Icons.view_list, filled: true),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => context.push(RoutePaths.searchMap),
                    child: _iconBtn(Icons.map_outlined),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: listings.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final item = listings[i];
                  return VerticalListingCard(
                    listing: item,
                    onTap: () => context.push('/property/rent/${item.id}'),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _pill(String label, {bool selected = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: selected ? AppColors.ink : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: selected ? AppColors.ink : AppColors.border),
      ),
      child: Text(
        label,
        style: AppTextStyles.medium14.copyWith(
          color: selected ? AppColors.surface : AppColors.ink,
        ),
      ),
    );
  }

  static Widget _iconBtn(IconData icon, {bool filled = false}) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: filled ? AppColors.ink : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.border),
      ),
      child: Icon(
        icon,
        size: 18,
        color: filled ? AppColors.surface : AppColors.ink,
      ),
    );
  }
}
