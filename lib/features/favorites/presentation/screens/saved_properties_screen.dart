import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:kiraya_central/shared/widgets/listing_cards.dart';

class SavedPropertiesScreen extends StatelessWidget {
  const SavedPropertiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = findOrPutController(() => FavoritesController());
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Obx(() {
          final saved = favorites.savedListings;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              Text(
                'Saved',
                style: AppTextStyles.display.copyWith(fontSize: 24, height: 36 / 24),
              ),
              const SizedBox(height: 16),
              Text(
                '${saved.length} listings saved',
                style: AppTextStyles.muted14,
              ),
              const SizedBox(height: 12),
              if (saved.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Text(
                      'No saved listings yet.',
                      style: AppTextStyles.muted14,
                    ),
                  ),
                )
              else
                for (final item in saved) ...[
                  CompactListingRow(
                    listing: item,
                    filledHeart: true,
                    onTap: () => context.push(
                      item.isSale
                          ? '/property/sale/${item.id}'
                          : '/property/rent/${item.id}',
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          );
        }),
      ),
    );
  }
}
