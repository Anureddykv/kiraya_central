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

  // Caches for Rent and Buy modes
  final _rentNewListings = <DemoListing>[].obs;
  final _buyNewListings = <DemoListing>[].obs;
  final _rentNearYouListings = <DemoListing>[].obs;
  final _buyNearYouListings = <DemoListing>[].obs;

  List<DemoListing> get fetchedNewList => isRent.value ? _rentNewListings : _buyNewListings;
  List<DemoListing> get fetchedNearYouList => isRent.value ? _rentNearYouListings : _buyNearYouListings;

  @override
  void onInit() {
    super.onInit();
    loadHomeData();
  }

  Future<void> loadHomeData({bool forceRefresh = false}) async {
    final isSale = !isRent.value;
    final city = selectedCity.value;

    // If cache already exists for this mode and not forcing refresh, don't block UI
    if (!forceRefresh) {
      if (isRent.value && _rentNewListings.isNotEmpty) return;
      if (!isRent.value && _buyNewListings.isNotEmpty) return;
    }

    isLoading.value = true;
    try {
      final newItems = await _homeRepository.getNewListings(
        isSale: isSale,
        perPage: 5,
      );
      final nearItems = await _homeRepository.getNearYouListings(
        cityOrLocality: city,
        isSale: isSale,
        perPage: 5,
      );

      if (isRent.value) {
        _rentNewListings.assignAll(newItems);
        _rentNearYouListings.assignAll(nearItems);
      } else {
        _buyNewListings.assignAll(newItems);
        _buyNearYouListings.assignAll(nearItems);
      }
    } catch (_) {
    } finally {
      isLoading.value = false;
    }
  }

  List<DemoListing> get filteredListings {
    final modeMatches = fetchedNewList;
    final limitedList = modeMatches.take(5).toList();

    if (selectedCategory.value == 'All') {
      return limitedList;
    }

    final query = selectedCategory.value.toLowerCase();
    return limitedList
        .where(
          (item) =>
              item.title.toLowerCase().contains(query) ||
              item.meta.toLowerCase().contains(query),
        )
        .toList();
  }

  List<DemoListing> get nearYouListings {
    return fetchedNearYouList.take(5).toList();
  }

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
      loadHomeData(forceRefresh: true);
    }
  }

  void markNotificationsRead() {
    hasUnreadNotifications.value = false;
  }
}
