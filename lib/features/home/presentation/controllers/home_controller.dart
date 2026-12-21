import 'package:get/get.dart';
import 'package:kiraya_central/features/home/data/repositories/home_repository_impl.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

class HomeController extends GetxController {
  HomeController({HomeRepositoryImpl? homeRepository})
      : _homeRepository = homeRepository ?? HomeRepositoryImpl();

  final HomeRepositoryImpl _homeRepository;

  /// What the chip says -> the API's property type ('' is every type).
  static const categoryCodes = {
    'All': '',
    'Apartment': 'residential_apartment',
    'Villa': 'villa',
    'Penthouse': 'penthouse',
    'Plot': 'vacant_land',
  };

  final isRent = true.obs;
  final selectedCategory = 'All'.obs;
  final selectedCity = 'Hyderabad'.obs;
  final isLoading = false.obs;
  final hasError = false.obs;

  final newListings = <DemoListing>[].obs;
  final nearYouListings = <DemoListing>[].obs;

  @override
  void onInit() {
    super.onInit();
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
      final (fresh, near) = await (
        _homeRepository.getNewListings(
          isSale: isSale,
          propertyType: categoryCodes[selectedCategory.value],
        ),
        _homeRepository.getNearYouListings(
          cityOrLocality: selectedCity.value,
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
}
