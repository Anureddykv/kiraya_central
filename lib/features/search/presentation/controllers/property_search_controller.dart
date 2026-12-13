import 'package:get/get.dart';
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

  final query = ''.obs;
  final isRentOnly = true.obs;
  final selectedLocality = RxnString('Hyderabad');
  final sortBy = SearchSortOption.newest.obs;
  final isMapView = false.obs;

  final RxList<String> recentSearches;

  String get sortLabel {
    switch (sortBy.value) {
      case SearchSortOption.newest:
        return 'Newest ↓';
      case SearchSortOption.priceLowToHigh:
        return 'Price ↑';
      case SearchSortOption.priceHighToLow:
        return 'Price ↓';
    }
  }

  List<DemoListing> get results {
    final q = query.value.trim().toLowerCase();
    final loc = selectedLocality.value?.trim().toLowerCase();

    final list = demoListings.where((item) {
      if (isRentOnly.value && item.isSale) return false;
      if (!isRentOnly.value && !item.isSale) return false;
      if (loc != null && loc.isNotEmpty && loc != 'hyderabad') {
        final inLoc = item.locality.toLowerCase().contains(loc) ||
            item.city.toLowerCase().contains(loc);
        if (!inLoc) return false;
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

  void toggleRentFilter() {
    isRentOnly.value = !isRentOnly.value;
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
}
