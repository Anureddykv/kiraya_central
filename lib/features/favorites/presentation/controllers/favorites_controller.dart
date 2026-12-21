import 'package:material_ui/material_ui.dart';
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
    ever(auth.isLoggedIn, (bool on) => on ? load() : _clear());
    if (auth.isLoggedIn.value) load();
  }

  /// Answers that arrive after signing out, or after a newer load, are dropped.
  int _request = 0;
  int _signOuts = 0;

  void _clear() {
    _request++;
    _signOuts++;
    isLoading.value = false;
    savedListings.clear();
  }

  Future<void> load() async {
    final request = ++_request;
    isLoading.value = true;
    hasError.value = false;
    try {
      final saved = await _repository.getFavorites();
      if (request == _request) savedListings.assignAll(saved);
    } catch (_) {
      if (request == _request) hasError.value = true;
    } finally {
      if (request == _request) isLoading.value = false;
    }
  }

  /// Flips the heart at once and puts it back if the server refuses.
  /// Returns what went wrong, or null.
  Future<String?> toggleSaved(DemoListing listing) async {
    final wasSaved = isSaved(listing);
    final signOuts = _signOuts;
    void apply(bool saved) => saved
        ? savedListings.insert(0, listing)
        : savedListings.removeWhere((l) => l.key == listing.key);
    apply(!wasSaved);
    try {
      await _repository.setSaved(listing, saved: !wasSaved);
      return null;
    } catch (e) {
      if (signOuts == _signOuts && isSaved(listing) != wasSaved) apply(wasSaved);
      return messageFor(e, fallback: 'Could not update your saved homes.');
    }
  }
}
