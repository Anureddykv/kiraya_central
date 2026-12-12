import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/shared/widgets/app_bottom_navigation.dart';

class PropertyMapScreen extends StatelessWidget {
  const PropertyMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                  _icon(Icons.tune),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _chip('Rent ×', true),
                  const SizedBox(width: 8),
                  _chip('Hyderabad ×', true),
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
                  _chip('Newest ↓', false),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: _icon(Icons.view_list),
                  ),
                  const SizedBox(width: 4),
                  _icon(Icons.map_outlined, filled: true),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.location_on, color: AppColors.muted),
                        SizedBox(height: 8),
                        Text('Map view · Hyderabad'),
                      ],
                    ),
                  ),
                  const Positioned(left: 48, top: 80, child: _PricePin('₹30k')),
                  const Positioned(right: 56, top: 64, child: _PricePin('₹30k')),
                  const Positioned(left: 80, top: 180, child: _PricePin('₹30k')),
                  const Positioned(right: 40, top: 200, child: _PricePin('₹50k')),
                  const Positioned(
                    bottom: 120,
                    left: 0,
                    right: 0,
                    child: Center(child: _PricePin('₹30k')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _chip(String label, bool selected) {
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

  static Widget _icon(IconData icon, {bool filled = false}) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: filled ? AppColors.ink : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.border),
      ),
      child: Icon(icon, size: 18, color: filled ? AppColors.surface : AppColors.ink),
    );
  }
}

class _PricePin extends StatelessWidget {
  const _PricePin(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: AppTextStyles.medium14.copyWith(color: AppColors.surface),
      ),
    );
  }
}
