import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/features/search/presentation/controllers/property_search_controller.dart';
import 'package:kiraya_central/shared/widgets/app_bottom_navigation.dart';
import 'package:kiraya_central/shared/widgets/app_bottom_sheet.dart';
import 'package:kiraya_central/shared/widgets/app_empty_state.dart';
import 'package:kiraya_central/shared/widgets/app_error_widget.dart';
import 'package:kiraya_central/shared/widgets/app_loading_indicator.dart';
import 'package:kiraya_central/shared/widgets/listing_cards.dart';

class SearchResultsScreen extends StatefulWidget {
  const SearchResultsScreen({super.key});

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final search = findOrPutController(() => PropertySearchController());
      if (search.hasMore && !search.isLoadingMore.value) {
        search.loadNextPage();
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final search = findOrPutController(() => PropertySearchController());
    final profile = findOrPutController(() => ProfileController());

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: const PlatformPostFab(),
      bottomNavigationBar: const AppBottomNavigation(current: AppTab.search),
      body: SafeArea(
        child: Obx(() {
          final isAndroid = profile.isAndroidPlatform;
          final listings = search.results;
          final locality = search.selectedLocality.value;
          final total = search.totalCount.value;
          final countLabel = total == 1 ? '1 home' : '$total homes';

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => context.pop(),
                      icon: Icon(
                        isAndroid ? Icons.arrow_back : Icons.chevron_left,
                        color: AppColors.ink,
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 44,
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(
                            isAndroid ? AppRadius.full : AppRadius.md,
                          ),
                          border: Border.all(color: AppColors.focusBorder),
                        ),
                        child: Text(
                          locality ?? 'All areas',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.body14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => showSearchFiltersSheet(context),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Icon(Icons.tune,
                            size: 18, color: AppColors.ink),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: search.toggleRentFilter,
                      child: _filterChip(
                        '${search.listingTypeFilter.value} ×',
                        isAndroid: isAndroid,
                      ),
                    ),
                    if (locality != null) ...[
                      const SizedBox(width: 8),
                      Flexible(
                        child: GestureDetector(
                          onTap: search.clearLocalityFilter,
                          child: _filterChip(
                            '$locality ×',
                            isAndroid: isAndroid,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        countLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.muted14,
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => _showSortBottomSheet(context, search),
                      child: _pill('Sort ▾'),
                    ),
                    const SizedBox(width: 8),
                    _ViewModeToggle(
                      isMapSelected: false,
                      onSelectList: () => search.setMapView(false),
                      onSelectMap: () {
                        search.setMapView(true);
                        context.push(RoutePaths.searchMap);
                      },
                    ),
                  ],
                ),
              ),
              if (search.notice.value != null && !search.isLoading.value)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Text(search.notice.value!, style: AppTextStyles.caption),
                ),
              if (search.isOffline.value)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: OfflineBanner(onRetry: search.retry),
                ),
              Expanded(
                child: search.hasError.value
                    ? AppErrorWidget(onRetry: search.retry)
                    : search.isLoading.value
                        ? ListView(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                            children: const [AppLoadingIndicator()],
                          )
                        : listings.isEmpty
                            ? AppEmptyState(
                                icon: Icons.search,
                                title: 'No results found',
                                subtitle:
                                    'Try adjusting your filters or searching a different area.',
                                actionLabel: 'Clear filters',
                                onAction: search.clearAllFilters,
                              )
                            : ListView.separated(
                                controller: _scrollController,
                                padding:
                                    const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                itemCount: search.hasMore
                                    ? listings.length + 1
                                    : listings.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, i) {
                                  if (i >= listings.length) {
                                    return const Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 16),
                                      child: Center(
                                        child: SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                                  final item = listings[i];
                                  return VerticalListingCard(
                                    listing: item,
                                    onTap: () => context.push(
                                      item.isSale
                                          ? '/property/sale/${item.id}'
                                          : '/property/rent/${item.id}',
                                    ),
                                  );
                                },
                              ),
              ),
            ],
          );
        }),
      ),
    );
  }

  static Widget _filterChip(String label, {required bool isAndroid}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isAndroid ? AppColors.photoFallback : AppColors.ink,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(
          color: isAndroid ? const Color(0xFF9DB2C8) : AppColors.ink,
        ),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.medium14.copyWith(
          color: isAndroid ? AppColors.ink : AppColors.surface,
        ),
      ),
    );
  }

  static Widget _pill(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(label, style: AppTextStyles.medium14),
    );
  }

  void _showSortBottomSheet(BuildContext context, PropertySearchController search) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Sort results', style: AppTextStyles.h2),
                const SizedBox(height: 16),
                for (final option in [
                  (SearchSortOption.newest, 'Newest first'),
                  (SearchSortOption.priceLowToHigh, 'Price: Low to High'),
                  (SearchSortOption.priceHighToLow, 'Price: High to Low'),
                ])
                  ListTile(
                    title: Text(option.$2, style: AppTextStyles.body14),
                    trailing: search.sortBy.value == option.$1
                        ? const Icon(Icons.check, color: AppColors.ink)
                        : null,
                    onTap: () {
                      search.sortBy.value = option.$1;
                      search.fetchResults(reset: true);
                      Navigator.of(sheetContext).pop();
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ViewModeToggle extends StatelessWidget {
  const _ViewModeToggle({
    required this.isMapSelected,
    required this.onSelectList,
    required this.onSelectMap,
  });

  final bool isMapSelected;
  final VoidCallback onSelectList;
  final VoidCallback onSelectMap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: onSelectList,
            child: Container(
              width: 36,
              height: 34,
              color: !isMapSelected ? AppColors.ink : AppColors.surface,
              child: Icon(
                Icons.view_list,
                size: 18,
                color: !isMapSelected ? AppColors.surface : AppColors.ink,
              ),
            ),
          ),
          GestureDetector(
            onTap: onSelectMap,
            child: Container(
              width: 36,
              height: 34,
              color: isMapSelected ? AppColors.ink : AppColors.surface,
              child: Icon(
                Icons.map_outlined,
                size: 18,
                color: isMapSelected ? AppColors.surface : AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
