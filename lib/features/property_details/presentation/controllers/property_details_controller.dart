import 'package:get/get.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

class PropertyDetailsController extends GetxController {
  final currentPhotoIndex = 0.obs;
  final showAllAmenities = false.obs;
  final scheduledListingIds = <String>{}.obs;
  final lastActionMessage = RxnString();

  final selectedVisitDate = RxnString();
  final selectedVisitTime = RxnString();

  static const visitDates = [
    'Mon 9',
    'Tue 10',
    'Wed 11',
    'Thu 12',
    'Fri 13',
    'Sat 14',
  ];

  static const visitTimes = [
    '10:00 AM',
    '11:00 AM',
    '12:00 PM',
    '2:00 PM',
    '3:00 PM',
    '4:00 PM',
  ];

  bool get canConfirmVisit =>
      selectedVisitDate.value != null && selectedVisitTime.value != null;

  void setPhotoIndex(int index) {
    currentPhotoIndex.value = index;
  }

  void toggleShowAllAmenities() {
    showAllAmenities.value = !showAllAmenities.value;
  }

  void selectVisitDate(String date) {
    selectedVisitDate.value = date;
  }

  void selectVisitTime(String time) {
    selectedVisitTime.value = time;
  }

  void resetVisitSelection() {
    selectedVisitDate.value = null;
    selectedVisitTime.value = null;
  }

  bool isVisitScheduled(String listingId) =>
      scheduledListingIds.contains(listingId);

  void scheduleVisit(DemoListing listing, {String? when}) {
    final resolvedWhen = when ??
        ((selectedVisitDate.value != null && selectedVisitTime.value != null)
            ? '${selectedVisitDate.value}, ${selectedVisitTime.value}'
            : 'Tomorrow, 11:00 AM');
    scheduledListingIds.add(listing.id);
    lastActionMessage.value = 'Visit requested for ${listing.title}';
    if (Get.isRegistered<ProfileController>()) {
      Get.find<ProfileController>().addVisitRequest(
        title: listing.title,
        when: resolvedWhen,
      );
    }
  }
}
