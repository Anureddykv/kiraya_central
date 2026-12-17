import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/features/search/data/repositories/search_repository_impl.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

class PropertyDetailsController extends GetxController {
  PropertyDetailsController({
    SearchRepositoryImpl? searchRepository,
    String? type,
    String? id,
  })  : _searchRepository = searchRepository ?? SearchRepositoryImpl() {
    if (type != null && id != null) {
      loadListingDetails(type, id);
    } else {
      isLoading.value = false;
    }
  }

  final SearchRepositoryImpl _searchRepository;
  final listing = Rxn<DemoListing>();
  final isLoading = false.obs;
  final hasError = false.obs;

  Future<void> loadListingDetails(String type, String id) async {
    isLoading.value = true;
    hasError.value = false;
    try {
      listing.value = await _searchRepository.getPropertyDetails(type, id);
      hasError.value = listing.value == null;
    } catch (_) {
      hasError.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  final currentPhotoIndex = 0.obs;
  final showAllAmenities = false.obs;
  final scheduledListingIds = <String>{}.obs;
  final lastActionMessage = RxnString();

  final selectedVisitDate = RxnString();
  final selectedVisitTime = RxnString();

  static const visitDates = ['Mon 9', 'Tue 10', 'Wed 11', 'Thu 12', 'Fri 13', 'Sat 14'];
  static const visitTimes = ['10:00 AM', '11:00 AM', '12:00 PM', '2:00 PM', '3:00 PM', '4:00 PM'];

  bool get canConfirmVisit => selectedVisitDate.value != null && selectedVisitTime.value != null;

  void setPhotoIndex(int index) => currentPhotoIndex.value = index;
  void toggleShowAllAmenities() => showAllAmenities.value = !showAllAmenities.value;
  void selectVisitDate(String date) => selectedVisitDate.value = date;
  void selectVisitTime(String time) => selectedVisitTime.value = time;
  void resetVisitSelection() {
    selectedVisitDate.value = null;
    selectedVisitTime.value = null;
  }

  bool isVisitScheduled(String listingId) => scheduledListingIds.contains(listingId);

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

  Future<void> makePhoneCall(String phone, BuildContext context) async {
    final cleanPhone = phone.replaceAll(RegExp(r'[^\d+]'), '');
    final uri = Uri.parse('tel:$cleanPhone');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return;
      }
      await launchUrl(uri);
    } catch (_) {}
  }

  Future<void> openWhatsApp(String phone, String propertyTitle, BuildContext context) async {
    final digitsOnly = phone.replaceAll(RegExp(r'\D'), '');
    final formattedPhone = digitsOnly.length == 10 ? '91$digitsOnly' : digitsOnly;
    final message = Uri.encodeComponent('Hi, I am interested in "$propertyTitle" on Kiraya Central.');
    final nativeUri = Uri.parse('whatsapp://send?phone=$formattedPhone&text=$message');
    final webUri = Uri.parse('https://wa.me/$formattedPhone?text=$message');

    try {
      if (await canLaunchUrl(nativeUri)) {
        await launchUrl(nativeUri, mode: LaunchMode.externalApplication);
        return;
      }
      if (await canLaunchUrl(webUri)) {
        await launchUrl(webUri, mode: LaunchMode.externalApplication);
        return;
      }
    } catch (_) {}
  }

  Future<void> shareProperty(DemoListing listing, BuildContext context) async {
    final text = 'Check out this property on Kiraya Central:\n${listing.title}\nPrice: ${listing.priceLabel}\nLocation: ${listing.locationLine}';
    try {
      await Share.share(text, subject: listing.title);
    } catch (_) {
      Clipboard.setData(ClipboardData(text: text));
    }
  }

  Future<void> openGoogleMaps(DemoListing listing, BuildContext context) async {
    final lat = listing.latitude;
    final lng = listing.longitude;
    final queryText = listing.fullAddress.isNotEmpty
        ? listing.fullAddress
        : (listing.locationLine.isNotEmpty ? listing.locationLine : listing.title);
    final address = Uri.encodeComponent(queryText);

    final uri = (lat != null && lng != null)
        ? Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng')
        : Uri.parse('https://www.google.com/maps/search/?api=1&query=$address');

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return;
      }
      await launchUrl(uri);
    } catch (_) {}
  }
}
