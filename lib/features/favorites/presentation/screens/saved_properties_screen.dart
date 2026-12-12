import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';
import 'package:kiraya_central/shared/widgets/listing_cards.dart';

class SavedPropertiesScreen extends StatelessWidget {
  const SavedPropertiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final saved = demoListings.where((l) => !l.isSale).take(3).toList();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Text('Saved', style: AppTextStyles.display.copyWith(fontSize: 24, height: 36 / 24)),
            const SizedBox(height: 16),
            Text('${saved.length} listings saved', style: AppTextStyles.muted14),
            const SizedBox(height: 12),
            for (final item in saved) ...[
              CompactListingRow(
                listing: item,
                filledHeart: true,
                onTap: () => context.push('/property/rent/${item.id}'),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}
