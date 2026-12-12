import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/shared/widgets/app_bottom_navigation.dart';
import 'package:kiraya_central/shared/widgets/app_button.dart';

class GuestProfileScreen extends StatelessWidget {
  const GuestProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: const AppBottomNavigation(current: AppTab.profile),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Text('Profile', style: AppTextStyles.display.copyWith(fontSize: 24)),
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
                  Text('Not signed in', style: AppTextStyles.h3),
                  const SizedBox(height: 4),
                  Text(
                    'Sign in to access your listings and saved homes.',
                    style: AppTextStyles.muted14,
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    label: 'Sign in',
                    height: 48,
                    onPressed: () => context.go(RoutePaths.login),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('Settings', style: AppTextStyles.h3),
            const SizedBox(height: 12),
            _card([
              _switchRow('Notifications', true),
              const Divider(height: 1, color: AppColors.border),
              _simpleRow('Language', 'English'),
              const Divider(height: 1, color: AppColors.border),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Prototype platform',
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
                          _mini('ios', true),
                          _mini('android', false),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ]),
            const SizedBox(height: 16),
            _card([
              _nav('Help & contact'),
              const Divider(height: 1, color: AppColors.border),
              _nav('Terms of use'),
              const Divider(height: 1, color: AppColors.border),
              _nav('Privacy policy'),
            ]),
          ],
        ),
      ),
    );
  }

  static Widget _card(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: children),
    );
  }

  static Widget _switchRow(String label, bool value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTextStyles.body14)),
          const SizedBox(width: 8),
          Switch(value: value, onChanged: (_) {}, activeThumbColor: AppColors.surface, activeTrackColor: AppColors.ink),
        ],
      ),
    );
  }

  static Widget _simpleRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTextStyles.body14)),
          const SizedBox(width: 8),
          Text(value, style: AppTextStyles.body14),
        ],
      ),
    );
  }

  static Widget _nav(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTextStyles.body14)),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right, size: 16, color: AppColors.muted),
        ],
      ),
    );
  }

  static Widget _mini(String label, bool selected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: selected ? AppColors.ink : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: selected ? AppColors.surface : AppColors.ink,
        ),
      ),
    );
  }
}
