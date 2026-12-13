import 'package:get/get.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

class PropertyDetailsController extends GetxController {
  final showAllAmenities = false.obs;
  final scheduledListingIds = <String>{}.obs;
  final lastActionMessage = RxnString();

  void toggleShowAllAmenities() {
    showAllAmenities.value = !showAllAmenities.value;
  }

  bool isVisitScheduled(String listingId) =>
      scheduledListingIds.contains(listingId);

  void scheduleVisit(DemoListing listing, {String when = 'Tomorrow, 11:00 AM'}) {
    scheduledListingIds.add(listing.id);
    lastActionMessage.value = 'Visit requested for ${listing.title}';
    if (Get.isRegistered<ProfileController>()) {
      Get.find<ProfileController>().addVisitRequest(
        title: listing.title,
        when: when,
      );
    }
  }
}
