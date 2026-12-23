import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:kiraya_central/core/errors/error_handler.dart';
import 'package:kiraya_central/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:kiraya_central/features/profile/data/models/profile_models.dart';
import 'package:kiraya_central/features/profile/data/repositories/profile_repository_impl.dart';

class ProfileController extends GetxController {
  ProfileController({ProfileRepositoryImpl? repository})
      : _repository = repository ?? ProfileRepositoryImpl();

  final ProfileRepositoryImpl _repository;

  static String detectDefaultPlatform() =>
      defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';

  final prototypePlatform = detectDefaultPlatform().obs;
  final notificationsEnabled = true.obs;
  final language = 'English'.obs;

  bool get isAndroidPlatform => prototypePlatform.value == 'android';
  bool get isIosPlatform => prototypePlatform.value == 'ios';

  final profile = Rxn<UserProfile>();
  final myListings = <MyListing>[].obs;
  final quota = Rxn<ListingQuota>();
  final visitRequests = <VisitRequest>[].obs;
  final isLoading = false.obs;
  final hasError = false.obs;

  @override
  void onInit() {
    super.onInit();
    if (!Get.isRegistered<AuthController>()) return;
    final auth = Get.find<AuthController>();
    ever(auth.isLoggedIn, (bool on) => on ? load() : _clear());
    if (auth.isLoggedIn.value) load();
  }

  void toggleNotifications(bool value) {
    notificationsEnabled.value = value;
  }

  void setLanguage(String value) {
    language.value = value;
  }

  void setPrototypePlatform(String platform) {
    prototypePlatform.value = platform;
  }

  /// Answers that arrive after signing out, or after a newer load, are dropped.
  int _request = 0;

  void _clear() {
    _request++;
    isLoading.value = false;
    profile.value = null;
    myListings.clear();
    quota.value = null;
    visitRequests.clear();
    hasError.value = false;
  }

  Future<void> load() async {
    final request = ++_request;
    isLoading.value = true;
    hasError.value = false;
    try {
      final (me, (listings, left), visits) = await (
        _repository.getProfile(),
        _repository.getMyListings(),
        _repository.getVisitRequests(),
      ).wait;
      if (request != _request) return;
      _show(me);
      myListings.assignAll(listings);
      quota.value = left;
      visitRequests.assignAll(visits);
    } catch (_) {
      if (request == _request) hasError.value = true;
    } finally {
      if (request == _request) isLoading.value = false;
    }
  }

  /// The signed-in name and phone are used across the app, so they follow.
  void _show(UserProfile me) {
    profile.value = me;
    final user = Get.find<AuthController>().currentUser;
    user.value = user.value?.copyWith(
      name: me.name.isEmpty ? null : me.name,
      phone: me.phone,
    );
  }

  /// Returns what went wrong, or null.
  Future<String?> saveProfile({
    required String firstName,
    required String lastName,
    required String phone,
  }) async {
    final current = profile.value;
    if (current == null) return 'Your profile has not loaded yet.';
    try {
      _show(
        await _repository.updateProfile(
          current.copyWith(
            firstName: firstName.trim(),
            lastName: lastName.trim(),
            phone: phone.trim(),
          ),
        ),
      );
      return null;
    } catch (e) {
      return messageFor(e, fallback: 'Could not save your profile.');
    }
  }

  /// Returns what went wrong, or null.
  Future<String?> deleteListing(MyListing listing) async {
    try {
      await _repository.deleteListing(listing);
      await load();
      return null;
    } catch (e) {
      return messageFor(e, fallback: 'Could not delete the listing.');
    }
  }
}
