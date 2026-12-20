import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/core/errors/error_handler.dart';
import 'package:kiraya_central/features/property_details/data/repositories/visit_repository_impl.dart';
import 'package:kiraya_central/features/search/data/repositories/search_repository_impl.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

class PropertyDetailsController extends GetxController {
  PropertyDetailsController({
    SearchRepositoryImpl? searchRepository,
    VisitRepositoryImpl? visitRepository,
    String? type,
    String? id,
  })  : _searchRepository = searchRepository ?? SearchRepositoryImpl(),
        _visitRepository = visitRepository ?? VisitRepositoryImpl() {
    if (type != null && id != null) {
      loadListingDetails(type, id);
    } else {
      isLoading.value = false;
    }
  }

  final SearchRepositoryImpl _searchRepository;
  final VisitRepositoryImpl _visitRepository;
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
  final scheduledListingKeys = <String>{}.obs;

  void setPhotoIndex(int index) => currentPhotoIndex.value = index;
  void toggleShowAllAmenities() => showAllAmenities.value = !showAllAmenities.value;

  bool isVisitScheduled(DemoListing listing) =>
      scheduledListingKeys.contains(listing.key);

  /// The next two weeks, starting today in India, where the homes are.
  static List<DateTime> visitDates([DateTime? now]) {
    final india = (now ?? DateTime.now())
        .toUtc()
        .add(const Duration(hours: 5, minutes: 30));
    return [
      for (var i = 0; i < 14; i++)
        DateTime.utc(india.year, india.month, india.day + i),
    ];
  }

  /// Returns what went wrong, or null once the owner has been asked.
  Future<String?> requestVisit(
    DemoListing listing, {
    required String name,
    required String phone,
    required DateTime date,
    required String slot,
    String? email,
  }) async {
    try {
      await _visitRepository.requestVisit(
        listing,
        name: name,
        phone: phone,
        date: date.toIso8601String().substring(0, 10),
        slot: slot,
        email: email,
      );
      scheduledListingKeys.add(listing.key);
      return null;
    } catch (e) {
      return messageFor(e, fallback: 'Could not send the request. Please try again.');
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
    // Many numbers are stored as dialled inside India, with a leading 0.
    final digitsOnly = phone.replaceAll(RegExp(r'\D'), '').replaceFirst(RegExp('^0+'), '');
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

  Future<void> openVideo(String url) async {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  Future<void> shareProperty(DemoListing listing, BuildContext context) async {
    final text = 'Check out this property on Kiraya Central:\n${listing.title}\nPrice: ${listing.priceLabel}\nLocation: ${listing.locationLine}\n${AppConfig.productionUrl}/properties/${listing.type}/${listing.id}';
    try {
      await SharePlus.instance.share(ShareParams(text: text, subject: listing.title));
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
