import 'dart:io';

import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:kiraya_central/core/constants/storage_keys.dart';
import 'package:kiraya_central/core/errors/error_handler.dart';
import 'package:kiraya_central/core/services/image_picker_service.dart';
import 'package:kiraya_central/core/services/razorpay_checkout.dart';
import 'package:kiraya_central/core/storage/secure_storage_service.dart';
import 'package:kiraya_central/core/utils/session_id.dart';
import 'package:kiraya_central/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/features/property_listing/data/repositories/property_listing_repository_impl.dart';
import 'package:kiraya_central/features/property_listing/domain/entities/property_draft.dart';
import 'package:kiraya_central/features/search/data/repositories/search_repository_impl.dart';

/// How paying the listing fee ended, and what to tell the owner.
typedef PaymentResult = ({bool paid, String message});

class PropertyListingController extends GetxController {
  PropertyListingController({
    PropertyListingRepositoryImpl? repository,
    SearchRepositoryImpl? places,
    this._storage = const SecureStorageService(),
    this._pickPhotos = pickPhotos,
    this._checkout = openRazorpayCheckout,
  })  : _repository = repository ?? PropertyListingRepositoryImpl(),
        _places = places ?? SearchRepositoryImpl();

  final PropertyListingRepositoryImpl _repository;
  final SearchRepositoryImpl _places;
  final SecureStorageService _storage;
  final Future<List<String>> Function() _pickPhotos;
  final Future<Map<String, String>?> Function(Map<String, dynamic>) _checkout;

  final draft = const PropertyDraft().obs;
  final currentStep = 1.obs;
  final isSubmitting = false.obs;
  final isPaying = false.obs;
  final validationError = RxnString();

  final states = <String>[].obs;
  final amenities = <Amenity>[].obs;
  final choicesFailed = false.obs;

  final created = Rxn<CreatedListing>();

  /// Goes up when fields are filled in for the user, so the text boxes redraw.
  final filledIn = 0.obs;

  @override
  void onInit() {
    super.onInit();
    loadChoices();
    _openDraft();
  }

  /// A saved draft, or a fresh one that already knows who is posting.
  Future<void> _openDraft() async {
    final saved = await _storage.read(StorageKeys.listingDraft);
    if (saved != null) {
      final restored = PropertyDraft.fromJson(saved);
      draft.value = restored.copyWith(
        // The phone may have cleared its copies since.
        photos: restored.photos.where((p) => File(p).existsSync()).toList(),
      );
    } else if (Get.isRegistered<AuthController>()) {
      final user = Get.find<AuthController>().currentUser.value;
      draft.value = draft.value.copyWith(
        contactName: user?.name,
        contactPhone: user?.phone,
      );
    }
    filledIn.value++;
  }

  Future<void> loadChoices() async {
    choicesFailed.value = false;
    try {
      final (s, a) = await _repository.getChoices();
      states.assignAll(s);
      amenities.assignAll(a);
    } catch (_) {
      choicesFailed.value = true;
    }
  }

  void edit(PropertyDraft Function(PropertyDraft d) change) {
    draft.value = change(draft.value);
    validationError.value = null;
  }

  /// True when [step] is complete; otherwise shows what is missing.
  bool finishStep(int step) {
    validationError.value = draft.value.problemIn(step);
    if (validationError.value != null) return false;
    currentStep.value = (step + 1).clamp(1, 6);
    return true;
  }

  void toggleAmenity(int id) => edit((d) {
        final next = {...d.amenityIds};
        if (!next.remove(id)) next.add(id);
        return d.copyWith(amenityIds: next);
      });

  // ------------------------------------------------------------------ address

  String _session = newSessionId();

  Future<List<PlaceSuggestion>> suggestAddresses(String text) =>
      _places.getPlaceSuggestions(text, _session);

  /// Typing over a picked address drops its pin: it may be another place now.
  void typeAddress(String text) =>
      edit((d) => d.copyWith(address: text).pinnedAt(null, null));

  Future<void> pickAddress(PlaceSuggestion suggestion) async {
    final place = await _places.resolvePlace(suggestion, _session);
    _session = newSessionId();
    edit((d) {
      if (place == null) return d.copyWith(address: suggestion.text).pinnedAt(null, null);
      return d
          .copyWith(
            address: place.address,
            city: place.city.isEmpty ? null : place.city,
            state: states.contains(place.state) ? place.state : null,
            zip: place.zip.isEmpty ? null : place.zip,
          )
          .pinnedAt(place.lat, place.lng);
    });
    filledIn.value++;
  }

  // ------------------------------------------------------------------- photos

  Future<void> addPhotos() async {
    try {
      final picked = await _pickPhotos();
      edit((d) => d.copyWith(photos: [...d.photos, ...picked]));
    } catch (_) {
      validationError.value =
          'Could not open your photos. Allow access in the phone settings and try again.';
    }
  }

  void removePhotoAt(int index) =>
      edit((d) => d.copyWith(photos: [...d.photos]..removeAt(index)));

  // ------------------------------------------------------------------ publish

  Future<void> saveDraft() =>
      _storage.write(StorageKeys.listingDraft, draft.value.toJson());

  /// True once the server has the listing; see [created] for what is left to do.
  Future<bool> publishListing() async {
    if (isSubmitting.value) return false;
    for (var step = 1; step <= 6; step++) {
      final problem = draft.value.problemIn(step);
      if (problem != null) {
        validationError.value = 'Step $step: $problem';
        return false;
      }
    }
    isSubmitting.value = true;
    validationError.value = null;
    try {
      created.value = await _repository.createListing(draft.value);
      await _storage.delete(StorageKeys.listingDraft);
      _refreshMyListings();
      return true;
    } catch (e) {
      validationError.value =
          messageFor(e, fallback: 'Could not publish the listing. Please try again.');
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  void _refreshMyListings() {
    if (Get.isRegistered<ProfileController>()) Get.find<ProfileController>().load();
  }

  Future<PaymentResult> payFee(String type, String id) async {
    if (isPaying.value) return (paid: false, message: 'A payment is already open.');
    isPaying.value = true;
    try {
      final result = await _checkout(await _repository.startPayment(type, id));
      if (result == null) return (paid: false, message: 'Payment cancelled.');
      return switch (await _repository.verifyPayment(result)) {
        'success' => (paid: true, message: 'Paid. Your listing is live.'),
        'failed' => (
            paid: false,
            message: 'The payment did not go through. Please try again.',
          ),
        _ => (
            paid: false,
            message: 'We are confirming your payment. Your listing goes live once it clears.',
          ),
      };
    } on CheckoutFailed {
      return (paid: false, message: 'The payment did not go through. Please try again.');
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map && data['code'] == 'already-paid') {
        return (paid: true, message: 'Already paid. Your listing is live.');
      }
      return (
        paid: false,
        message: messageFor(e, fallback: 'Could not start the payment. Please try again.'),
      );
    } finally {
      isPaying.value = false;
      _refreshMyListings();
    }
  }

  /// Ready for another listing.
  void resetDraft() {
    draft.value = const PropertyDraft();
    currentStep.value = 1;
    created.value = null;
    validationError.value = null;
    _openDraft();
  }
}
