import 'package:get/get.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

class HomeController extends GetxController {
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
  final allListings = demoListings.obs;

  List<DemoListing> get filteredListings {
    final modeMatches = allListings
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

  List<DemoListing> get nearYouListings => filteredListings.take(3).toList();

  void setRentMode(bool rent) {
    isRent.value = rent;
  }

  void selectCategory(String category) {
    selectedCategory.value = category;
  }

  void setCity(String city) {
    selectedCity.value = city;
  }

  void markNotificationsRead() {
    hasUnreadNotifications.value = false;
  }
}
