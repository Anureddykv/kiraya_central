import 'package:kiraya_central/shared/models/demo_listing.dart';

class FavoritesRepositoryImpl {
  FavoritesRepositoryImpl({dynamic apiClient});

  Future<List<DemoListing>> getFavorites() async {
    return demoListings.take(3).toList();
  }

  Future<void> toggleFavorite(String type, String id, bool save) async {
    await Future.delayed(const Duration(milliseconds: 100));
  }
}
