import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

enum SearchSortOption { newest, priceLowToHigh, priceHighToLow }

class PropertySearchController extends GetxController {
  PropertySearchController({
    List<String> initialRecent = defaultRecentSearches,
  }) : recentSearches = List<String>.from(initialRecent).obs;

  static const defaultRecentSearches = [
    'Kondapur, Hyderabad',
    '2 BHK near Hitech City',
    'Gachibowli furnished',
    'Marredpally 3 BHK',
  ];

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

  static const propertyTypes = [
    'Apartment',
    'Villa',
    'Penthouse',
    'Independent house',
    'Plot',
  ];

  static const furnishingOptions = [
    'Furnished',
    'Semi-furnished',
    'Unfurnished',
  ];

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
  final isOffline = false.obs;
  final hasError = false.obs;

  final RxList<String> recentSearches;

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

  List<DemoListing> get results {
    final q = query.value.trim().toLowerCase();
    final loc = selectedLocality.value?.trim().toLowerCase();
    final typeFilter = listingTypeFilter.value;
    final bhk = selectedBhk.value;
    final furnishing = selectedFurnishing.value?.toLowerCase();
    final baths = selectedBathrooms.value;
    final minBudgetK = budgetRange.value.start;
    final maxBudgetK = budgetRange.value.end;

    final list = demoListings.where((item) {
      if (typeFilter == AppStrings.rent && item.isSale) return false;
      if (typeFilter == AppStrings.buy && !item.isSale) return false;

      if (loc != null && loc.isNotEmpty && loc != 'hyderabad') {
        final inLoc = item.locality.toLowerCase().contains(loc) ||
            item.city.toLowerCase().contains(loc);
        if (!inLoc) return false;
      }

      if (selectedPropertyTypes.isNotEmpty) {
        final matchesType = selectedPropertyTypes.any(
          (t) => item.title.toLowerCase().contains(t.toLowerCase()),
        );
        if (!matchesType) return false;
      }

      if (bhk != null) {
        if (bhk == '4+') {
          final parsed = int.tryParse(item.meta.split(' ').first) ?? 0;
          if (parsed < 4) return false;
        } else if (!item.meta.startsWith('$bhk BHK')) {
          return false;
        }
      }

      if (furnishing != null) {
        final itemFurnishing = item.furnishing.toLowerCase();
        if (furnishing == 'semi-furnished') {
          if (itemFurnishing != 'semi' && itemFurnishing != 'semi-furnished') {
            return false;
          }
        } else if (itemFurnishing != furnishing) {
          return false;
        }
      }

      if (baths != null) {
        if (baths == '4+') {
          final parsed = int.tryParse(item.baths) ?? 0;
          if (parsed < 4) return false;
        } else if (item.baths != baths) {
          return false;
        }
      }

      if (!item.isSale && (minBudgetK > 5 || maxBudgetK < 100)) {
        final priceRupees = _extractNumericPrice(item.priceLabel);
        final priceK = priceRupees / 1000.0;
        if (priceK < minBudgetK || priceK > maxBudgetK) return false;
      }

      if (q.isNotEmpty) {
        final matches = item.title.toLowerCase().contains(q) ||
            item.locality.toLowerCase().contains(q) ||
            item.city.toLowerCase().contains(q) ||
            item.meta.toLowerCase().contains(q);
        if (!matches) return false;
      }

      return true;
    }).toList();

    if (sortBy.value != SearchSortOption.newest) {
      list.sort((a, b) {
        final priceA = _extractNumericPrice(a.priceLabel);
        final priceB = _extractNumericPrice(b.priceLabel);
        return sortBy.value == SearchSortOption.priceLowToHigh
            ? priceA.compareTo(priceB)
            : priceB.compareTo(priceA);
      });
    }

    return list;
  }

  int _extractNumericPrice(String priceLabel) {
    final digits = priceLabel.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digits) ?? 0;
  }

  void updateQuery(String value) {
    query.value = value;
  }

  void applySearch(String value) {
    final trimmed = value.trim();
    query.value = trimmed;
    if (trimmed.isNotEmpty && !recentSearches.contains(trimmed)) {
      recentSearches.insert(0, trimmed);
    }
  }

  void selectLocality(String locality) {
    selectedLocality.value = locality;
    query.value = '';
  }

  void clearLocalityFilter() {
    selectedLocality.value = null;
  }

  void setListingTypeFilter(String type) {
    listingTypeFilter.value = type;
    isRentOnly.value = type == AppStrings.rent;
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
  }

  void setBhkFilter(String? bhk) {
    selectedBhk.value = selectedBhk.value == bhk ? null : bhk;
  }

  void setBudgetRange(RangeValues range) {
    budgetRange.value = range;
  }

  void setFurnishingFilter(String? value) {
    selectedFurnishing.value =
        selectedFurnishing.value == value ? null : value;
  }

  void setBathroomsFilter(String? value) {
    selectedBathrooms.value =
        selectedBathrooms.value == value ? null : value;
  }

  void resetFilters() {
    listingTypeFilter.value = AppStrings.rent;
    isRentOnly.value = true;
    selectedPropertyTypes.clear();
    selectedBhk.value = null;
    budgetRange.value = const RangeValues(5, 100);
    selectedFurnishing.value = null;
    selectedBathrooms.value = null;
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
    isLoading.value = false;
  }
}
