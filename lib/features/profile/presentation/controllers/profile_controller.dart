import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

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
  static String detectDefaultPlatform() =>
      defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';

  final notificationsEnabled = true.obs;
  final language = 'English'.obs;
  final prototypePlatform = detectDefaultPlatform().obs;

  bool get isAndroidPlatform => prototypePlatform.value == 'android';
  bool get isIosPlatform => prototypePlatform.value == 'ios';

  final myListings = <UserListingItem>[
    const UserListingItem(title: '3 BHK, Kondapur', status: 'Live'),
    const UserListingItem(title: '2 BHK, Hitech City', status: 'Under review'),
    const UserListingItem(title: '1 BHK, Madhapur', status: 'Draft'),
  ].obs;

  final visitRequests = <VisitRequestItem>[
    const VisitRequestItem(
      title: '3 BHK, Kondapur',
      when: 'Sat 14, 11:00 AM',
      status: 'Confirmed',
    ),
    const VisitRequestItem(
      title: '2 BHK, Gachibowli',
      when: 'Fri 20, 2:00 PM',
      status: 'Pending',
    ),
  ].obs;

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
