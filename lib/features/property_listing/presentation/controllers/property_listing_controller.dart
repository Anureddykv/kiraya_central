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
/// [pending]: Razorpay has the money, the server has not confirmed it yet.
typedef PaymentResult = ({bool paid, bool pending, String message});

class PropertyListingController extends GetxController {
  PropertyListingController({
    PropertyListingRepositoryImpl? repository,
    SearchRepositoryImpl? places,
    this._storage = const SecureStorageService(),
    this._pickPhotos = pickPhotos,
    this._pickVideo = pickVideo,
    this._checkout = openRazorpayCheckout,
  })  : _repository = repository ?? PropertyListingRepositoryImpl(),
        _places = places ?? SearchRepositoryImpl();

  final PropertyListingRepositoryImpl _repository;
  final SearchRepositoryImpl _places;
  final SecureStorageService _storage;
  final Future<List<String>> Function() _pickPhotos;
  final Future<String?> Function() _pickVideo;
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

  /// The listing being changed, or null while a new one is written.
  final editing = Rxn<({String type, String id})>();

  /// Something was changed since the draft was opened.
  bool hasChanges = false;

  /// Goes up when fields are filled in for the user, so the text boxes redraw.
  final filledIn = 0.obs;

  @override
  void onInit() {
    super.onInit();
    loadChoices();
    _openDraft();
    if (Get.isRegistered<AuthController>()) {
      ever(Get.find<AuthController>().isLoggedIn, (bool on) => on ? _openDraft() : _leave());
    }
  }

  /// Whose draft this is: a phone can be shared, and a draft holds a name and number.
  String? _owner;

  /// Signed out, perhaps only because the sign-in ran out. Unsaved work is kept
  /// for this person, and the next one starts empty.
  void _leave() {
    final unsaved = editing.value != null
        ? _pausedDraft
        : hasChanges
            ? draft.value
            : null;
    if (unsaved != null) _store(unsaved);
    _owner = null;
    _pausedDraft = null;
    _unpaidOrders.clear();
    _startEmpty();
  }

  void _startEmpty() {
    draft.value = const PropertyDraft();
    editing.value = null;
    currentStep.value = 1;
    created.value = null;
    validationError.value = null;
    hasChanges = false;
    filledIn.value++;
  }

  /// This person's saved draft, or a fresh one that already knows who is posting.
  Future<void> _openDraft() async {
    final user = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>().currentUser.value
        : null;
    _owner = user?.id;
    final saved = await _storage.read(StorageKeys.listingDraft);
    // Signed out, typed or opened a listing to edit while this was being read.
    if (_owner != user?.id || hasChanges || editing.value != null) return;
    if (saved != null && saved['userId'] == _owner) {
      final restored = PropertyDraft.fromJson(saved);
      draft.value = restored.copyWith(
        // The phone may have cleared its copies since.
        photos: restored.photos.where((p) => File(p).existsSync()).toList(),
        videos: restored.videos.where((p) => File(p).existsSync()).toList(),
      );
    } else {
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
    hasChanges = true;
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
            // Blanks too: the old address's PIN code must not stay on a new one.
            city: place.city,
            state: states.isEmpty || states.contains(place.state) ? place.state : '',
            zip: place.zip,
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

  void removeSavedPhoto(int id) =>
      edit((d) => d.copyWith(savedPhotos: {...d.savedPhotos}..remove(id)));

  // ------------------------------------------------------------------- videos

  static const _mb = 1024 * 1024;

  Future<void> addVideo() async {
    try {
      final path = await _pickVideo();
      if (path == null) return;
      if (File(path).lengthSync() > 50 * _mb) {
        validationError.value = 'A video can be at most 50 MB. Trim it or pick a shorter one.';
        return;
      }
      edit((d) => d.copyWith(videos: [...d.videos, path]));
    } catch (_) {
      validationError.value =
          'Could not open your videos. Allow access in the phone settings and try again.';
    }
  }

  void removeVideoAt(int index) =>
      edit((d) => d.copyWith(videos: [...d.videos]..removeAt(index)));

  void removeSavedVideo(int id) =>
      edit((d) => d.copyWith(savedVideos: {...d.savedVideos}..remove(id)));

  // ------------------------------------------------------------------ publish

  /// False when the phone could not save it.
  Future<bool> saveDraft() => _store(draft.value);

  Future<bool> _store(PropertyDraft unsaved) => _storage.write(
        StorageKeys.listingDraft,
        {...unsaved.toJson(), 'userId': _owner},
      );

  /// What stops the listing from being sent, or null.
  String? _problem() {
    for (var step = 1; step <= 6; step++) {
      final problem = draft.value.problemIn(step);
      if (problem != null) return 'Step $step: $problem';
    }
    final files = [...draft.value.photos, ...draft.value.videos];
    final size = files.fold(0, (sum, path) => sum + File(path).lengthSync());
    // The server takes 58 MB in one go, the form's own text included.
    return size > 57 * _mb
        ? 'Step 5: Photos and videos can be 57 MB together. Remove some, and add them later by editing the listing.'
        : null;
  }

  /// Sends the draft with [send]. Returns the server's answer, or null with
  /// [validationError] saying why.
  Future<CreatedListing?> _submit(
    Future<CreatedListing> Function(void Function() onSent) send, {
    required String fallback,
  }) async {
    if (isSubmitting.value) return null;
    isSubmitting.value = true;
    var sent = false;
    try {
      validationError.value = _problem();
      if (validationError.value != null) return null;
      return await send(() => sent = true);
    } catch (e) {
      if (sent && isOfflineError(e)) {
        _refreshMyListings();
        validationError.value =
            'The connection dropped after sending. It may already be saved: check My listings before trying again.';
      } else {
        validationError.value = messageFor(e, fallback: fallback);
      }
      return null;
    } finally {
      isSubmitting.value = false;
    }
  }

  /// True once the server has the listing; see [created] for what is left to do.
  Future<bool> publishListing() async {
    final done = await _submit(
      (onSent) => _repository.createListing(draft.value, onSent: onSent),
      fallback: 'Could not publish the listing. Please try again.',
    );
    if (done == null) return false;
    // Emptied at once: a full form left behind could be published a second time.
    _startEmpty();
    created.value = done;
    await _storage.delete(StorageKeys.listingDraft);
    _openDraft();
    _refreshMyListings();
    return true;
  }

  // ------------------------------------------------------------------ editing

  /// The new listing that was being written when an edit was opened.
  PropertyDraft? _pausedDraft;

  /// The listing being fetched for editing, as `type-id`, or null.
  final opening = RxnString();

  /// Opens one of my listings in the form. Returns what went wrong, or null.
  Future<String?> startEditing(String type, String id) async {
    final owner = _owner;
    opening.value = '$type-$id';
    try {
      final opened = await _repository.getForEditing(type, id);
      if (owner != _owner) return 'You were signed out. Please sign in again.';
      if (editing.value == null && hasChanges) _pausedDraft = draft.value;
      _opened = opened;
      draft.value = opened;
      editing.value = (type: type, id: id);
      currentStep.value = 1;
      validationError.value = null;
      hasChanges = false;
      filledIn.value++;
      return null;
    } catch (e) {
      return messageFor(e, fallback: 'Could not open the listing. Please try again.');
    } finally {
      opening.value = null;
    }
  }

  /// The listing as it was on the server when it was opened.
  PropertyDraft _opened = const PropertyDraft();

  /// Back to the new listing that was being written, if there was one.
  void stopEditing() {
    if (editing.value == null) return;
    final paused = _pausedDraft;
    _pausedDraft = null;
    _startEmpty();
    if (paused == null) {
      _openDraft();
    } else {
      draft.value = paused;
      hasChanges = true;
    }
  }

  /// Saves the edit. Returns what to tell the owner, or null when it was not
  /// saved and [validationError] says why.
  Future<({String message, bool complete})?> saveEdits() async {
    final target = editing.value;
    if (target == null) return null;
    final changed = draft.value;
    final opened = _opened;
    final saved = await _submit(
      (onSent) => _repository.updateListing(target.type, target.id, changed, onSent: onSent),
      fallback: 'Could not save the changes. Please try again.',
    );
    if (saved == null) return null;

    // After the save: a listing must never be without a photo, so new ones go in first.
    final skipped = [...saved.skippedFiles];
    Future<void> remove(Iterable<int> ids, Future<void> Function(int id) delete) async {
      for (final id in ids) {
        try {
          await delete(id);
        } catch (e) {
          skipped.add(messageFor(e, fallback: 'A photo or video could not be removed.'));
        }
      }
    }

    isSubmitting.value = true; // Still saving: the form stays put.
    await remove(
      opened.savedPhotos.keys.where((id) => !changed.savedPhotos.containsKey(id)),
      (id) => _repository.deletePhoto(saved.type, saved.id, id),
    );
    await remove(
      opened.savedVideos.difference(changed.savedVideos),
      (id) => _repository.deleteVideo(saved.type, saved.id, id),
    );
    isSubmitting.value = false;
    stopEditing();
    _refreshMyListings();
    return skipped.isEmpty
        ? (message: 'Changes saved', complete: true)
        : (message: 'Saved, but: ${skipped.toSet().join(' ')}', complete: false);
  }

  void _refreshMyListings() {
    if (Get.isRegistered<ProfileController>()) Get.find<ProfileController>().load();
  }

  /// Orders started but not paid. The server starts no new one for 15 minutes,
  /// so after a closed or failed checkout the same order is opened again.
  final _unpaidOrders = <String, Map<String, dynamic>>{};

  Future<Map<String, dynamic>> _order(String type, String id) async {
    try {
      return _unpaidOrders['$type-$id'] = await _repository.startPayment(type, id);
    } on DioException catch (e) {
      final unpaid = _unpaidOrders['$type-$id'];
      final data = e.response?.data;
      if (unpaid != null && data is Map && data['code'] == 'payment-in-progress') return unpaid;
      rethrow;
    }
  }

  /// Razorpay has the money by now, so not hearing back is never "try again".
  Future<String> _verify(Map<String, String> result) async {
    try {
      return await _repository.verifyPayment(result);
    } catch (_) {
      return 'pending';
    }
  }

  static PaymentResult _unpaid(String message) =>
      (paid: false, pending: false, message: message);

  Future<PaymentResult> payFee(String type, String id) async {
    if (isPaying.value) return _unpaid('A payment is already open.');
    isPaying.value = true;
    try {
      final result = await _checkout(await _order(type, id));
      if (result == null) {
        return _unpaid('Payment cancelled. You can pay any time from your profile.');
      }
      _unpaidOrders.remove('$type-$id');
      return switch (await _verify(result)) {
        'success' => (paid: true, pending: false, message: 'Paid. Your listing is live.'),
        'failed' => _unpaid('The payment did not go through. Please try again.'),
        _ => (
            paid: false,
            pending: true,
            message: 'We are confirming your payment. Do not pay again: your listing goes live once it clears.',
          ),
      };
    } on CheckoutFailed {
      return _unpaid('The payment did not go through. Please try again.');
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map && data['code'] == 'already-paid') {
        return (paid: true, pending: false, message: 'Already paid. Your listing is live.');
      }
      return _unpaid(messageFor(e, fallback: 'Could not start the payment. Please try again.'));
    } finally {
      isPaying.value = false;
      _refreshMyListings();
    }
  }

  /// Ready for another listing.
  void resetDraft() {
    _startEmpty();
    _openDraft();
  }
}
