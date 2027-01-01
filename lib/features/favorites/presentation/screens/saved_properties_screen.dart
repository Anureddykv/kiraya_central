import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:kiraya_central/shared/widgets/app_empty_state.dart';
import 'package:kiraya_central/shared/widgets/app_error_widget.dart';
import 'package:kiraya_central/shared/widgets/app_loading_indicator.dart';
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
          if (saved.isEmpty) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.saved,
                    style: AppTextStyles.display
                        .copyWith(fontSize: 24, height: 36 / 24),
                  ),
                  Expanded(
                    child: favorites.isLoading.value
                        ? Column(
                            children: const [
                              SizedBox(height: 16),
                              CompactListingRowSkeleton(),
                              SizedBox(height: 12),
                              CompactListingRowSkeleton(),
                              SizedBox(height: 12),
                              CompactListingRowSkeleton(),
                            ],
                          )
                        : favorites.hasError.value
                            ? AppErrorWidget(onRetry: favorites.load)
                            : AppEmptyState(
                      icon: Icons.favorite_border,
                      title: AppStrings.noSavedListings,
                      subtitle: AppStrings.savedListingsSubtitle,
                      actionLabel: AppStrings.browseListings,
                      onAction: () => context.go(RoutePaths.home),
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
            children: [
              Text(
                AppStrings.saved,
                style:
                    AppTextStyles.display.copyWith(fontSize: 24, height: 36 / 24),
              ),
              const SizedBox(height: 16),
              Text(
                saved.length == 1 ? '1 listing saved' : '${saved.length} listings saved',
                style: AppTextStyles.muted14,
              ),
              const SizedBox(height: 12),
              for (final item in saved) ...[
                CompactListingRow(
                  listing: item,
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
