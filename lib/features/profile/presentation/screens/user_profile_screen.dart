import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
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
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.photoFallback,
                    child: Text('R', style: AppTextStyles.h2),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Raju', style: AppTextStyles.h3),
                        Text('+91 98765 43210', style: AppTextStyles.muted14),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Text('My listings', style: AppTextStyles.h3),
                const Spacer(),
                GestureDetector(
                  onTap: () => context.push(RoutePaths.listingType),
                  child: Text('Post new', style: AppTextStyles.medium14),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _statusRow('3 BHK, Kondapur', 'Live', const Color(0xFF1B7A4B)),
            _statusRow('2 BHK, Hitech City', 'Under review', AppColors.muted),
            _statusRow('1 BHK, Madhapur', 'Draft', AppColors.muted),
            const SizedBox(height: 24),
            Text('Visit requests', style: AppTextStyles.h3),
            const SizedBox(height: 12),
            _visit('3 BHK, Kondapur', 'Sat 14, 11:00 AM', 'Confirmed'),
            _visit('2 BHK, Gachibowli', 'Fri 20, 2:00 PM', 'Pending'),
            const SizedBox(height: 24),
            Text('Settings', style: AppTextStyles.h3),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: [
                        Text('Notifications', style: AppTextStyles.body14),
                        const Spacer(),
                        Switch(
                          value: true,
                          onChanged: (_) {},
                          activeThumbColor: AppColors.surface,
                          activeTrackColor: AppColors.ink,
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                    child: Row(
                      children: [
                        Text('Language', style: AppTextStyles.body14),
                        const Spacer(),
                        Text('English', style: AppTextStyles.body14),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => context.go(RoutePaths.guestProfile),
              child: Text('View guest profile', style: AppTextStyles.muted14),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _statusRow(String title, String status, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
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
              status,
              style: AppTextStyles.caption.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _visit(String title, String when, String status) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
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
                  maxLines: 1,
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
