import 'package:get/get.dart';
import 'package:kiraya_central/features/home/data/repositories/home_repository_impl.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

class HomeController extends GetxController {
  HomeController({HomeRepositoryImpl? homeRepository})
      : _homeRepository = homeRepository ?? HomeRepositoryImpl();

  final HomeRepositoryImpl _homeRepository;

  static const categories = [
    'All',
    'Apartment',
    'Villa',
    'Penthouse',
    'Plot',
  ];

  final isRent = true.obs;
  final selectedCategory = 'All'.obs;
  final selectedCity = 'Hyderabad'.obs;
  final hasUnreadNotifications = true.obs;
  final isLoading = false.obs;

  final fetchedNewListings = <DemoListing>[].obs;
  final fetchedNearYouListings = <DemoListing>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadHomeData();
  }

  Future<void> loadHomeData() async {
    isLoading.value = true;
    final isSale = !isRent.value;
    final city = selectedCity.value;

    final newItems = await _homeRepository.getNewListings(isSale: isSale);
    final nearItems = await _homeRepository.getNearYouListings(
      cityOrLocality: city,
      isSale: isSale,
    );

    fetchedNewListings.assignAll(newItems);
    fetchedNearYouListings.assignAll(nearItems);
    isLoading.value = false;
  }

  List<DemoListing> get filteredListings {
    final modeMatches = fetchedNewListings.isNotEmpty
        ? fetchedNewListings
        : demoListings
            .where((item) => isRent.value ? !item.isSale : item.isSale)
            .toList();

    if (selectedCategory.value == 'All') {
      return modeMatches;
    }

    final query = selectedCategory.value.toLowerCase();
    final categoryMatches = modeMatches
        .where(
          (item) =>
              item.title.toLowerCase().contains(query) ||
              item.meta.toLowerCase().contains(query),
        )
        .toList();

    return categoryMatches;
  }

  List<DemoListing> get nearYouListings => fetchedNearYouListings.isNotEmpty
      ? fetchedNearYouListings
      : filteredListings.take(3).toList();

  void setRentMode(bool rent) {
    if (isRent.value != rent) {
      isRent.value = rent;
      loadHomeData();
    }
  }

  void selectCategory(String category) {
    selectedCategory.value = category;
  }

  void setCity(String city) {
    if (selectedCity.value != city) {
      selectedCity.value = city;
      loadHomeData();
    }
  }

  void markNotificationsRead() {
    hasUnreadNotifications.value = false;
  }
}
