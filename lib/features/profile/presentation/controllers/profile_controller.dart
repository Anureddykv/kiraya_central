import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:kiraya_central/features/profile/data/repositories/profile_repository_impl.dart';

class UserListingItem {
  const UserListingItem({
    required this.title,
    required this.status,
  });

  final String title;
  final String status;

  bool get isLive => status == 'Live';
}

class VisitRequestItem {
  const VisitRequestItem({
    required this.title,
    required this.when,
    required this.status,
  });

  final String title;
  final String when;
  final String status;
}

class ProfileController extends GetxController {
  ProfileController({ProfileRepositoryImpl? repository})
      : _repository = repository ?? ProfileRepositoryImpl();

  final ProfileRepositoryImpl _repository;

  static String detectDefaultPlatform() =>
      defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';

  final notificationsEnabled = true.obs;
  final language = 'English'.obs;
  final prototypePlatform = detectDefaultPlatform().obs;

  bool get isAndroidPlatform => prototypePlatform.value == 'android';
  bool get isIosPlatform => prototypePlatform.value == 'ios';

  final myListings = <UserListingItem>[].obs;
  final visitRequests = <VisitRequestItem>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchProfileData();
  }

  Future<void> fetchProfileData() async {
    isLoading.value = true;
    try {
      final listings = await _repository.getMyListings();
      myListings.assignAll(listings);

      final visits = await _repository.getVisitRequests();
      visitRequests.assignAll(visits);
    } catch (e) {
      debugPrint('[PROFILE CONTROLLER] Error fetching profile data: $e');
    } finally {
      isLoading.value = false;
    }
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

  void addUserListing({required String title, required String status}) {
    myListings.insert(0, UserListingItem(title: title, status: status));
  }

  void addVisitRequest({
    required String title,
    required String when,
    String status = 'Pending',
  }) {
    visitRequests.insert(
      0,
      VisitRequestItem(title: title, when: when, status: status),
    );
  }
}
