import 'package:get/get.dart';
import 'package:kiraya_central/core/errors/error_handler.dart';
import 'package:kiraya_central/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:kiraya_central/features/favorites/data/repositories/favorites_repository_impl.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

/// The signed-in user's saved homes, kept on the server.
class FavoritesController extends GetxController {
  FavoritesController({FavoritesRepositoryImpl? repository})
      : _repository = repository ?? FavoritesRepositoryImpl();

  final FavoritesRepositoryImpl _repository;

  final savedListings = <DemoListing>[].obs;
  final isLoading = false.obs;
  final hasError = false.obs;

  bool isSaved(DemoListing listing) =>
      savedListings.any((l) => l.key == listing.key);

  @override
  void onInit() {
    super.onInit();
    if (!Get.isRegistered<AuthController>()) return;
    final auth = Get.find<AuthController>();
    ever(auth.isLoggedIn, (bool on) => on ? load() : savedListings.clear());
    if (auth.isLoggedIn.value) load();
  }

  Future<void> load() async {
    isLoading.value = true;
    hasError.value = false;
    try {
      savedListings.assignAll(await _repository.getFavorites());
    } catch (_) {
      hasError.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  /// Flips the heart at once and puts it back if the server refuses.
  /// Returns what went wrong, or null.
  Future<String?> toggleSaved(DemoListing listing) async {
    final wasSaved = isSaved(listing);
    void apply(bool saved) => saved
        ? savedListings.insert(0, listing)
        : savedListings.removeWhere((l) => l.key == listing.key);
    apply(!wasSaved);
    try {
      await _repository.setSaved(listing, saved: !wasSaved);
      return null;
    } catch (e) {
      apply(wasSaved);
      return messageFor(e, fallback: 'Could not update your saved homes.');
    }
  }
}
