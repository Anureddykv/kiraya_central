import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/features/search/presentation/controllers/property_search_controller.dart';
import 'package:kiraya_central/features/search/presentation/widgets/search_bar.dart';
import 'package:kiraya_central/features/search/presentation/widgets/search_filter_chips.dart';
import 'package:kiraya_central/features/search/presentation/widgets/search_suggestions.dart';
import 'package:kiraya_central/shared/widgets/app_bottom_sheet.dart';

class PropertySearchScreen extends StatelessWidget {
  const PropertySearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final search = findOrPutController(() => PropertySearchController());
    void searchPlace(String place) {
      if (place.trim().isEmpty) return;
      FocusScope.of(context).unfocus();
      search.applySearch(place);
      context.push(RoutePaths.searchResults);
    }

    final profile = findOrPutController(() => ProfileController());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Obx(() {
          final isAndroid = profile.isAndroidPlatform;
          final recent = search.recentSearches;
          final suggestions = search.placeSuggestions;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
            children: [
              Text(AppStrings.search,
                  style: AppTextStyles.display.copyWith(fontSize: 24)),
              const SizedBox(height: 16),
              PropertySearchBar(
                isAndroid: isAndroid,
                onChanged: search.onQueryChanged,
                onSubmitted: searchPlace,
              ),
              for (final place in suggestions)
                ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  leading: const Icon(Icons.location_on_outlined, size: 18, color: AppColors.muted),
                  title: Text(place.label, style: AppTextStyles.body14),
                  subtitle: place.secondary.isEmpty
                      ? null
                      : Text(place.secondary, style: AppTextStyles.caption),
                  onTap: () => searchPlace(place.text),
                ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await showSearchFiltersSheet(context);
                    if (context.mounted) {
                      context.push(RoutePaths.searchResults);
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.muted,
                    side: const BorderSide(color: AppColors.border),
                    backgroundColor: AppColors.surface,
                    shape: isAndroid
                        ? RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          )
                        : const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.tune, size: 16),
                  label: Text(AppStrings.filters),
                ),
              ),
              const SizedBox(height: 20),
              SearchSuggestionsList(
                recentSearches: recent,
                onClear: search.clearRecentSearches,
                onSelect: searchPlace,
              ),
              const SizedBox(height: 16),
              Text(
                AppStrings.popularLocalities,
                style:
                    AppTextStyles.medium14.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              SearchFilterChips(
                localities: PropertySearchController.popularLocalities,
                onSelect: searchPlace,
              ),
            ],
          );
        }),
      ),
    );
  }
}
