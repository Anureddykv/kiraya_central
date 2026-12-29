import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';
import 'package:kiraya_central/core/errors/error_handler.dart';
import 'package:kiraya_central/core/utils/session_id.dart';
import 'package:kiraya_central/features/search/data/repositories/search_repository_impl.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

enum SearchSortOption { newest, priceLowToHigh, priceHighToLow }

class PropertySearchController extends GetxController {
  PropertySearchController({SearchRepositoryImpl? searchRepository})
      : _searchRepository = searchRepository ?? SearchRepositoryImpl();

  final SearchRepositoryImpl _searchRepository;

  static const rentOrBuy = 'Rent or buy';

  static const popularLocalities = [
    'Kondapur',
    'Hitech City',
    'Gachibowli',
    'Madhapur',
    'Marredpally',
    'Banjara Hills',
    'Jubilee Hills',
    'Kukatpally',
  ];

  /// What the filter sheet shows -> the API's code. Replaced by the server's lists.
  final propertyTypes = <String, String>{
    'Apartment': 'residential_apartment',
    'Independent house': 'single_family_home',
    'Villa': 'villa',
    'Penthouse': 'penthouse',
    'Plot / Land': 'vacant_land',
  }.obs;
  final furnishingOptions = <String, String>{
    'Unfurnished': 'unfurnished',
    'Semi-furnished': 'semi_furnished',
    'Furnished': 'furnished',
  }.obs;

  /// A count on a chip -> the API's buckets ("4+" is four, and five or more).
  static const roomBuckets = {'1': '1', '2': '2', '3': '3', '4+': '4,5plus'};

  final listingTypeFilter = AppStrings.rent.obs; // 'Rent' | 'Buy' | 'Rent or buy'
  final selectedLocality = RxnString('Hyderabad');
  final selectedPropertyTypes = <String>{}.obs;
  final selectedBhk = RxnString();
  final budgetRange = const RangeValues(5, 100).obs;
  final selectedFurnishing = RxnString();
  final selectedBathrooms = RxnString();
  final selectedRadius = '25 km'.obs;
  static const radiusOptions = ['5 km', '10 km', '25 km', '50 km'];

  void setRadius(String r) {
    selectedRadius.value = r;
    fetchResults(reset: true);
  }

  final sortBy = SearchSortOption.newest.obs;
  final isMapView = false.obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final isOffline = false.obs;
  final hasError = false.obs;

  final resultsList = <DemoListing>[].obs;
  final currentPage = 1.obs;
  final totalPages = 1.obs;
  final totalCount = 0.obs;

  /// Why the results are wider than what was asked for, or null.
  final notice = RxnString();

  final recentSearches = <String>[].obs;
  final placeSuggestions = <PlaceSuggestion>[].obs;

  bool get hasMore => currentPage.value < totalPages.value;
  List<DemoListing> get results => resultsList;

  // ------------------------------------------------------------------ budget

  bool get isBuy => listingTypeFilter.value == AppStrings.buy;

  /// A budget means nothing when rents and sale prices are mixed.
  bool get hasBudget => listingTypeFilter.value != rentOrBuy;

  /// The slider counts thousands a month for rent and lakhs for a sale.
  int get budgetUnit => isBuy ? 100000 : 1000;
  RangeValues get defaultBudget =>
      isBuy ? const RangeValues(10, 500) : const RangeValues(5, 100);

  String get budgetLabel {
    String money(double v) =>
        DemoListing.formatPrice(v.round() * budgetUnit, isSale: true);
    final open = budgetRange.value.end >= defaultBudget.end ? '+' : '';
    return 'Budget: ${money(budgetRange.value.start)} – '
        '${money(budgetRange.value.end)}$open${isBuy ? '' : ' a month'}';
  }

  // ------------------------------------------------------------- suggestions

  String _session = newSessionId();
  Timer? _typing;

  void onQueryChanged(String value) {
    _typing?.cancel();
    if (value.trim().length < 2) {
      placeSuggestions.clear();
      return;
    }
    final session = _session;
    _typing = Timer(const Duration(milliseconds: 300), () async {
      final found = await _searchRepository.getPlaceSuggestions(
        value,
        session,
        areas: true,
      );
      // Late answers are dropped: more was typed, or the search has been made.
      if (session == _session && _typing?.isActive != true) {
        placeSuggestions.assignAll(found);
      }
    });
  }

  /// Searches around a place, typed or picked.
  void applySearch(String place) {
    _typing?.cancel();
    placeSuggestions.clear();
    _session = newSessionId();
    final trimmed = place.trim();
    if (trimmed.isEmpty || trimmed.endsWith('-') || trimmed.length < 2) return;
    recentSearches
      ..remove(trimmed)
      ..insert(0, trimmed);
    if (recentSearches.length > 8) recentSearches.removeLast();
    selectLocality(trimmed);
  }

  @override
  void onInit() {
    super.onInit();
    loadFilterOptions();
    fetchResults(reset: true);
  }

  @override
  void onClose() {
    _typing?.cancel();
    super.onClose();
  }

  Future<void> loadFilterOptions() async {
    Map<String, String> choices(Object? list) => {
          for (final o in list is List ? list : const [])
            if (o is Map) '${o['label']}': '${o['value']}',
        };
    try {
      final options = await _searchRepository.getOptions();
      final types = choices(options['propertyTypes']);
      final furnishing = choices(options['furnishing']);
      if (types.isNotEmpty) propertyTypes.assignAll(types);
      if (furnishing.isNotEmpty) furnishingOptions.assignAll(furnishing);
    } catch (_) {
      // The built-in lists stay.
    }
  }

  String get sortLabel => switch (sortBy.value) {
        SearchSortOption.newest => 'Newest ↕',
        SearchSortOption.priceLowToHigh => 'Price ↑',
        SearchSortOption.priceHighToLow => 'Price ↓',
      };

  String get sortApiValue => switch (sortBy.value) {
        SearchSortOption.newest => 'newest',
        SearchSortOption.priceLowToHigh => 'price_asc',
        SearchSortOption.priceHighToLow => 'price_desc',
      };

  // ----------------------------------------------------------------- results

  /// Filters change faster than the network answers: only the latest counts.
  int _request = 0;

  Future<void> fetchResults({bool reset = false}) async {
    final request = ++_request;
    final page = reset ? 1 : currentPage.value + 1;
    reset ? isLoading.value = true : isLoadingMore.value = true;
    hasError.value = false;
    isOffline.value = false;
    final budget = budgetRange.value;
    final furnishing = selectedFurnishing.value; // GetX maps throw on a null key
    int rupees(double v) => v.round() * budgetUnit;
    try {
      final apiType = listingTypeFilter.value == AppStrings.buy
          ? 'sell'
          : (listingTypeFilter.value == AppStrings.rent ? 'rent' : null);

      final res = await _searchRepository.searchProperties(
        page: page,
        type: apiType,
        near: selectedLocality.value,
        sort: sortApiValue,
        propertyType: [
          for (final t in selectedPropertyTypes) ?propertyTypes[t],
        ].join(','),
        beds: roomBuckets[selectedBhk.value],
        baths: roomBuckets[selectedBathrooms.value],
        furnishing: furnishing == null ? null : furnishingOptions[furnishing],
        // An end left where it starts is no limit at all.
        minPrice: hasBudget && budget.start > defaultBudget.start
            ? rupees(budget.start)
            : null,
        maxPrice: hasBudget && budget.end < defaultBudget.end
            ? rupees(budget.end)
            : null,
      );
      if (request != _request) return;
      if (!res.placeFound) {
        resultsList.clear();
        totalCount.value = 0;
        totalPages.value = 0;
        notice.value = "No matching homes found for \"${selectedLocality.value}\".";
      } else {
        final loc = selectedLocality.value?.trim().toLowerCase();
        if (loc != null && loc.isNotEmpty) {
          final exact = res.items.where((item) =>
            item.locality.toLowerCase().contains(loc) ||
            item.locationLine.toLowerCase().contains(loc) ||
            item.city.toLowerCase().contains(loc)
          ).toList();
          final others = res.items.where((item) => !exact.contains(item)).toList();
          final orderedItems = [...exact, ...others];
          reset ? resultsList.assignAll(orderedItems) : resultsList.addAll(orderedItems);
        } else {
          reset ? resultsList.assignAll(res.items) : resultsList.addAll(res.items);
        }
        currentPage.value = page;
        totalCount.value = res.total;
        totalPages.value = res.totalPages;
        notice.value = res.relaxed.isNotEmpty
            ? 'No exact matches. Showing the closest homes, without your ${res.relaxed.join(' and ')} filter.'
            : null;
      }
    } catch (e) {
      if (request != _request) return;
      isOffline.value = isOfflineError(e);
      // A failed next page keeps what is already on screen.
      if (reset) hasError.value = true;
    } finally {
      if (request == _request) {
        isLoading.value = false;
        isLoadingMore.value = false;
      }
    }
  }

  Future<void> loadNextPage() async {
    if (isLoading.value || isLoadingMore.value || !hasMore) return;
    await fetchResults();
  }

  void retry() => fetchResults(reset: true);

  // ----------------------------------------------------------------- filters

  void selectLocality(String locality) {
    selectedLocality.value = locality;
    fetchResults(reset: true);
  }

  void clearLocalityFilter() {
    selectedLocality.value = null;
    fetchResults(reset: true);
  }

  void setListingTypeFilter(String type) {
    listingTypeFilter.value = type;
    budgetRange.value = defaultBudget;
    fetchResults(reset: true);
  }

  void toggleRentFilter() =>
      setListingTypeFilter(isBuy ? AppStrings.rent : AppStrings.buy);

  void togglePropertyType(String type) {
    if (!selectedPropertyTypes.add(type)) selectedPropertyTypes.remove(type);
    fetchResults(reset: true);
  }

  void _toggle(RxnString filter, String? value) {
    filter.value = filter.value == value ? null : value;
    fetchResults(reset: true);
  }

  void setBhkFilter(String? value) => _toggle(selectedBhk, value);
  void setFurnishingFilter(String? value) => _toggle(selectedFurnishing, value);
  void setBathroomsFilter(String? value) => _toggle(selectedBathrooms, value);

  /// While the slider moves; [setBudgetRange] searches once it is let go.
  void previewBudgetRange(RangeValues range) => budgetRange.value = range;

  void setBudgetRange(RangeValues range) {
    budgetRange.value = range;
    fetchResults(reset: true);
  }

  void _clearFilters() {
    listingTypeFilter.value = AppStrings.rent;
    selectedPropertyTypes.clear();
    selectedBhk.value = null;
    budgetRange.value = defaultBudget;
    selectedFurnishing.value = null;
    selectedBathrooms.value = null;
  }

  void resetFilters() {
    _clearFilters();
    fetchResults(reset: true);
  }

  void clearAllFilters() {
    _clearFilters();
    selectedLocality.value = null;
    fetchResults(reset: true);
  }

  /// "See all" on the home page: every home of one [type], around [near] if given.
  void browse(String type, {String? near}) {
    _clearFilters();
    selectedLocality.value = near;
    sortBy.value = SearchSortOption.newest;
    setListingTypeFilter(type);
  }

  void cycleSortOption() {
    const values = SearchSortOption.values;
    sortBy.value = values[(sortBy.value.index + 1) % values.length];
    fetchResults(reset: true);
  }

  void setMapView(bool value) => isMapView.value = value;

  void clearRecentSearches() {
    recentSearches.clear();
    recentSearches.refresh();
  }
}
