import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';
import 'package:kiraya_central/features/search/data/repositories/search_repository_impl.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

enum SearchSortOption { newest, priceLowToHigh, priceHighToLow }

class PropertySearchController extends GetxController {
  PropertySearchController({
    SearchRepositoryImpl? searchRepository,
    String? initialListingType,
    List<String> initialRecent = defaultRecentSearches,
  })  : _searchRepository = searchRepository ?? SearchRepositoryImpl(),
        recentSearches = List<String>.from(initialRecent).obs {
    if (initialListingType != null) {
      listingTypeFilter.value = initialListingType;
      isRentOnly.value = initialListingType == AppStrings.rent;
    }
  }

  final SearchRepositoryImpl _searchRepository;

  static const defaultRecentSearches = [
    'Kondapur, Hyderabad',
    '2 BHK near Hitech City',
    'Gachibowli furnished',
    'Marredpally 3 BHK',
  ];

  final popularLocalities = <String>[].obs;
  final propertyTypes = <String>[].obs;
  final furnishingOptions = <String>[].obs;

  final query = ''.obs;
  final isRentOnly = true.obs;
  final listingTypeFilter = AppStrings.rent.obs; // 'Rent' | 'Buy' | 'Rent or buy'
  final selectedLocality = RxnString('Hyderabad');
  final selectedPropertyTypes = <String>{}.obs;
  final selectedBhk = RxnString();
  final budgetRange = const RangeValues(5, 100).obs;
  final selectedFurnishing = RxnString();
  final selectedBathrooms = RxnString();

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

  bool get hasMore => currentPage.value < totalPages.value;

  final RxList<String> recentSearches;

  String _sessionUuid = '';

  String get _currentSession {
    if (_sessionUuid.isEmpty) {
      _sessionUuid = _generateUuid();
    }
    return _sessionUuid;
  }

  void resetSession() {
    _sessionUuid = _generateUuid();
  }

  static String _generateUuid() {
    final random = Random();
    return '${_randHex(random, 8)}-${_randHex(random, 4)}-${_randHex(random, 4)}-${_randHex(random, 4)}-${_randHex(random, 12)}';
  }

  static String _randHex(Random random, int count) {
    const chars = '0123456789abcdef';
    return List.generate(count, (_) => chars[random.nextInt(chars.length)]).join();
  }

  final placeSuggestions = <String>[].obs;

  Future<void> onQueryChanged(String val) async {
    query.value = val;
    if (val.trim().length < 2 || val.trim().length > 120) {
      placeSuggestions.clear();
      return;
    }
    try {
      final suggestions = await _searchRepository.getPlaceSuggestions(
        val,
        _currentSession,
        areas: true,
      );
      placeSuggestions.assignAll(suggestions);
    } catch (_) {
      placeSuggestions.clear();
    }
  }

  void pickSuggestion(String suggestion) {
    applySearch(suggestion);
    resetSession(); // Per spec A3: make a new session UUID once user picks a result
    placeSuggestions.clear();
  }

  @override
  void onInit() {
    super.onInit();
    loadFilterOptions();
    fetchResults(reset: true);
  }

  Future<void> loadFilterOptions() async {
    try {
      final areas = await _searchRepository.getMarketAreas('hyderabad');
      if (areas.isNotEmpty) {
        popularLocalities.assignAll(areas);
      } else {
        popularLocalities.assignAll([
          'Kondapur',
          'Hitech City',
          'Gachibowli',
          'Madhapur',
          'Marredpally',
          'Banjara Hills',
          'Jubilee Hills',
          'Kukatpally',
        ]);
      }

      final opts = await _searchRepository.getOptions();
      if (opts['propertyTypes'] is List) {
        propertyTypes.assignAll(
          (opts['propertyTypes'] as List).map((e) => e.toString()).toList(),
        );
      } else {
        propertyTypes.assignAll([
          'Apartment',
          'Villa',
          'Penthouse',
          'Independent house',
          'Plot',
        ]);
      }

      if (opts['furnishingOptions'] is List) {
        furnishingOptions.assignAll(
          (opts['furnishingOptions'] as List).map((e) => e.toString()).toList(),
        );
      } else {
        furnishingOptions.assignAll([
          'Furnished',
          'Semi-furnished',
          'Unfurnished',
        ]);
      }
    } catch (_) {
      popularLocalities.assignAll([
        'Kondapur',
        'Hitech City',
        'Gachibowli',
        'Madhapur',
        'Marredpally',
      ]);
      propertyTypes.assignAll([
        'Apartment',
        'Villa',
        'Penthouse',
        'Independent house',
        'Plot',
      ]);
      furnishingOptions.assignAll([
        'Furnished',
        'Semi-furnished',
        'Unfurnished',
      ]);
    }
  }

  String get sortLabel {
    switch (sortBy.value) {
      case SearchSortOption.newest:
        return 'Newest ↕';
      case SearchSortOption.priceLowToHigh:
        return 'Price ↑';
      case SearchSortOption.priceHighToLow:
        return 'Price ↓';
    }
  }

  String get sortApiValue {
    switch (sortBy.value) {
      case SearchSortOption.newest:
        return 'newest';
      case SearchSortOption.priceLowToHigh:
        return 'price_asc';
      case SearchSortOption.priceHighToLow:
        return 'price_desc';
    }
  }

  List<DemoListing> get results => resultsList;

  Future<void> fetchResults({bool reset = false}) async {
    if (reset) {
      currentPage.value = 1;
      isLoading.value = true;
      hasError.value = false;
    }

    final type = listingTypeFilter.value == AppStrings.buy ? 'sell' : 'rent';
    final near = selectedLocality.value ?? 'Hyderabad';

    try {
      final res = await _searchRepository.searchProperties(
        page: currentPage.value,
        perPage: 10,
        type: type,
        near: near,
        sort: sortApiValue,
        query: query.value.trim(),
        bhk: selectedBhk.value,
        furnishing: selectedFurnishing.value,
      );

      if (reset) {
        resultsList.assignAll(res.items);
      } else {
        resultsList.addAll(res.items);
      }
      totalCount.value = res.total;
      totalPages.value = res.totalPages;
    } catch (e) {
      hasError.value = true;
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> loadNextPage() async {
    if (isLoading.value || isLoadingMore.value || !hasMore) return;
    isLoadingMore.value = true;
    currentPage.value++;
    await fetchResults(reset: false);
  }

  void updateQuery(String value) {
    query.value = value;
    fetchResults(reset: true);
  }

  void applySearch(String value) {
    final trimmed = value.trim();
    query.value = trimmed;
    if (trimmed.isNotEmpty && !recentSearches.contains(trimmed)) {
      recentSearches.insert(0, trimmed);
    }
    fetchResults(reset: true);
  }

  void selectLocality(String locality) {
    selectedLocality.value = locality;
    query.value = '';
    fetchResults(reset: true);
  }

  void clearLocalityFilter() {
    selectedLocality.value = null;
    fetchResults(reset: true);
  }

  void setListingTypeFilter(String type) {
    listingTypeFilter.value = type;
    isRentOnly.value = type == AppStrings.rent;
    fetchResults(reset: true);
  }

  void toggleRentFilter() {
    if (listingTypeFilter.value == AppStrings.rent) {
      setListingTypeFilter(AppStrings.buy);
    } else {
      setListingTypeFilter(AppStrings.rent);
    }
  }

  void togglePropertyType(String type) {
    if (!selectedPropertyTypes.add(type)) {
      selectedPropertyTypes.remove(type);
    }
    fetchResults(reset: true);
  }

  void setBhkFilter(String? bhk) {
    selectedBhk.value = selectedBhk.value == bhk ? null : bhk;
    fetchResults(reset: true);
  }

  void setBudgetRange(RangeValues range) {
    budgetRange.value = range;
    fetchResults(reset: true);
  }

  void setFurnishingFilter(String? value) {
    selectedFurnishing.value =
        selectedFurnishing.value == value ? null : value;
    fetchResults(reset: true);
  }

  void setBathroomsFilter(String? value) {
    selectedBathrooms.value =
        selectedBathrooms.value == value ? null : value;
    fetchResults(reset: true);
  }

  void resetFilters() {
    listingTypeFilter.value = AppStrings.rent;
    isRentOnly.value = true;
    selectedPropertyTypes.clear();
    selectedBhk.value = null;
    budgetRange.value = const RangeValues(5, 100);
    selectedFurnishing.value = null;
    selectedBathrooms.value = null;
    fetchResults(reset: true);
  }

  void clearAllFilters() {
    resetFilters();
    query.value = '';
    selectedLocality.value = 'Hyderabad';
  }

  void cycleSortOption() {
    const values = SearchSortOption.values;
    final nextIndex = (values.indexOf(sortBy.value) + 1) % values.length;
    sortBy.value = values[nextIndex];
    fetchResults(reset: true);
  }

  void setMapView(bool value) {
    isMapView.value = value;
  }

  void clearRecentSearches() {
    recentSearches.clear();
  }

  void retry() {
    isOffline.value = false;
    hasError.value = false;
    fetchResults(reset: true);
  }
}
