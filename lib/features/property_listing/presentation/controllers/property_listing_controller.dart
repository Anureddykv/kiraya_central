import 'package:get/get.dart';
import 'package:kiraya_central/core/constants/app_assets.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/features/property_listing/domain/entities/property_draft.dart';

class PropertyListingController extends GetxController {
  final draft = const PropertyDraft().obs;
  final currentStep = 1.obs;
  final isSubmitting = false.obs;
  final savedDrafts = <PropertyDraft>[].obs;
  final validationError = RxnString();

  void setStep(int step) {
    currentStep.value = step.clamp(1, 6);
  }

  void setListingType(String value) {
    draft.value = draft.value.copyWith(listingType: value);
  }

  void setPropertyType(String value) {
    draft.value = draft.value.copyWith(propertyType: value);
  }

  void setBhk(String value) {
    draft.value = draft.value.copyWith(bhk: value);
  }

  void setCity(String value) {
    draft.value = draft.value.copyWith(city: value);
  }

  void setLocality(String value) {
    draft.value = draft.value.copyWith(locality: value);
    if (value.trim().isNotEmpty) {
      validationError.value = null;
    }
  }

  bool validateLocationStep() {
    if (draft.value.locality.trim().isEmpty) {
      validationError.value = 'Locality is required to continue';
      return false;
    }
    validationError.value = null;
    return true;
  }

  void clearValidationError() {
    validationError.value = null;
  }

  void setMonthlyRent(String value) {
    draft.value = draft.value.copyWith(monthlyRent: value);
  }

  void setAreaSqFt(String value) {
    draft.value = draft.value.copyWith(areaSqFt: value);
  }

  void setBathrooms(String value) {
    draft.value = draft.value.copyWith(bathrooms: value);
  }

  void setFurnishing(String value) {
    draft.value = draft.value.copyWith(furnishing: value);
  }

  void setDescription(String value) {
    draft.value = draft.value.copyWith(description: value);
  }

  void toggleAmenity(String amenity) {
    final next = Set<String>.from(draft.value.amenities);
    if (!next.add(amenity)) {
      next.remove(amenity);
    }
    draft.value = draft.value.copyWith(amenities: next);
  }

  void addSamplePhoto() {
    const samplePhotos = [
      AppAssets.kondapur,
      AppAssets.marredpally,
      AppAssets.maredpally,
      AppAssets.premiumKondapur,
    ];
    final nextIndex = draft.value.photos.length % samplePhotos.length;
    final next = List<String>.from(draft.value.photos)
      ..add(samplePhotos[nextIndex]);
    draft.value = draft.value.copyWith(photos: next);
  }

  void removePhotoAt(int index) {
    if (index < 0 || index >= draft.value.photos.length) return;
    final next = List<String>.from(draft.value.photos)..removeAt(index);
    draft.value = draft.value.copyWith(photos: next);
  }

  void setContactName(String value) {
    draft.value = draft.value.copyWith(contactName: value);
  }

  void setContactPhone(String value) {
    draft.value = draft.value.copyWith(contactPhone: value);
  }

  void saveDraft() {
    savedDrafts.add(draft.value);
    if (Get.isRegistered<ProfileController>()) {
      Get.find<ProfileController>().addUserListing(
        title: draft.value.summaryTitle,
        status: 'Draft',
      );
    }
  }

  void publishListing() {
    isSubmitting.value = true;
    if (Get.isRegistered<ProfileController>()) {
      Get.find<ProfileController>().addUserListing(
        title: draft.value.summaryTitle,
        status: 'Under review',
      );
    }
    isSubmitting.value = false;
  }

  void resetDraft() {
    draft.value = const PropertyDraft();
    currentStep.value = 1;
  }
}
