import 'package:get/get.dart';
import 'package:kiraya_central/features/home/data/repositories/home_repository_impl.dart';
import 'package:kiraya_central/features/search/data/repositories/search_repository_impl.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

class HomeController extends GetxController {
  HomeController({
    HomeRepositoryImpl? homeRepository,
    SearchRepositoryImpl? searchRepository,
  })  : _homeRepository = homeRepository ?? HomeRepositoryImpl(),
        _searchRepository = searchRepository ?? SearchRepositoryImpl();

  final HomeRepositoryImpl _homeRepository;
  final SearchRepositoryImpl _searchRepository;

  static const categoryCodes = {
    'All': '',
    'Apartment': 'residential_apartment',
    'Villa': 'villa',
    'Penthouse': 'penthouse',
    'Plot': 'vacant_land',
  };

  final isRent = true.obs;
  final selectedCategory = 'All'.obs;
  final selectedCity = ''.obs; // Dynamically loaded from API options
  final isLoading = false.obs;
  final hasError = false.obs;

  final newListings = <DemoListing>[].obs;
  final nearYouListings = <DemoListing>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadMetadataAndHomeData();
  }

  Future<void> loadMetadataAndHomeData() async {
    try {
      final opts = await _searchRepository.getOptions();
      if (opts['cities'] is List && (opts['cities'] as List).isNotEmpty) {
        final cities = (opts['cities'] as List).map((e) => e.toString()).toList();
        if (cities.isNotEmpty && selectedCity.value.isEmpty) {
          selectedCity.value = cities.first;
        }
      } else if (selectedCity.value.isEmpty) {
        selectedCity.value = 'Hyderabad';
      }

      if (opts['propertyTypes'] is List) {
        final map = <String, String>{'All': ''};
        for (final pt in opts['propertyTypes'] as List) {
          final name = pt.toString();
          map[name] = name.toLowerCase().replaceAll(' ', '_');
        }
        categoryCodes.assignAll(map);
      }
    } catch (_) {
      if (selectedCity.value.isEmpty) selectedCity.value = 'Hyderabad';
    }
    loadHomeData();
  }

  /// Taps come faster than answers: only the latest load is shown.
  int _request = 0;

  Future<void> loadHomeData() async {
    final request = ++_request;
    isLoading.value = true;
    hasError.value = false;
    try {
      final isSale = !isRent.value;
      final cityToUse = selectedCity.value.isNotEmpty ? selectedCity.value : 'Hyderabad';
      final (fresh, near) = await (
        _homeRepository.getNewListings(
          isSale: isSale,
          propertyType: categoryCodes[selectedCategory.value],
        ),
        _homeRepository.getNearYouListings(
          cityOrLocality: cityToUse,
          isSale: isSale,
        ),
      ).wait;
      if (request != _request) return;
      newListings.assignAll(fresh);
      nearYouListings.assignAll(near);
    } catch (_) {
      if (request == _request) hasError.value = true;
    } finally {
      if (request == _request) isLoading.value = false;
    }
  }

  void setRentMode(bool rent) {
    if (isRent.value == rent) return;
    isRent.value = rent;
    newListings.clear();
    nearYouListings.clear();
    loadHomeData();
  }

  void selectCategory(String category) {
    if (selectedCategory.value == category) return;
    selectedCategory.value = category;
    newListings.clear();
    loadHomeData();
  }

  void selectCity(String city) {
    if (selectedCity.value == city) return;
    selectedCity.value = city;
    nearYouListings.clear();
    loadHomeData();
  }
}
