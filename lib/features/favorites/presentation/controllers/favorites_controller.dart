import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:kiraya_central/features/favorites/data/repositories/favorites_repository_impl.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

class FavoritesController extends GetxController {
  FavoritesController({FavoritesRepositoryImpl? repository})
      : _repository = repository ?? FavoritesRepositoryImpl();

  final FavoritesRepositoryImpl _repository;

  final savedIds = <String>{}.obs;
  final savedListings = <DemoListing>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchFavorites();
  }

  Future<void> fetchFavorites() async {
    isLoading.value = true;
    try {
      final items = await _repository.getFavorites();
      savedListings.assignAll(items);
      savedIds.assignAll(items.map((e) => e.id));
    } catch (e) {
      debugPrint('[FAV CONTROLLER] Error fetching favorites: $e');
    } finally {
      isLoading.value = false;
    }
  }

  int get savedCount => savedIds.length;

  bool isSaved(String id) => savedIds.contains(id);

  Future<void> toggleSaved(dynamic listingOrId) async {
    String id;
    DemoListing? listing;

    if (listingOrId is DemoListing) {
      listing = listingOrId;
      id = listing.id;
    } else {
      id = listingOrId.toString();
      listing = savedListings.firstWhereOrNull((l) => l.id == id);
    }

    final type = listing != null ? (listing.isSale ? 'sell' : 'rent') : 'rent';
    final willSave = !savedIds.contains(id);

    if (willSave) {
      savedIds.add(id);
      if (listing != null && !savedListings.any((l) => l.id == id)) {
        savedListings.add(listing);
      }
    } else {
      savedIds.remove(id);
      savedListings.removeWhere((l) => l.id == id);
    }

    try {
      await _repository.toggleFavorite(type, id, willSave);
    } catch (e) {
      debugPrint('[FAV CONTROLLER] Error toggling favorite: $e');
    }
  }
}
