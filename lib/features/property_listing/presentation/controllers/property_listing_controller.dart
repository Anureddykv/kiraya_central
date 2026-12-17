import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:kiraya_central/core/constants/app_assets.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/features/property_listing/data/repositories/property_listing_repository_impl.dart';
import 'package:kiraya_central/features/property_listing/domain/entities/property_draft.dart';

class PropertyListingController extends GetxController {
  PropertyListingController({PropertyListingRepositoryImpl? repository})
      : _repository = repository ?? PropertyListingRepositoryImpl();

  final PropertyListingRepositoryImpl _repository;

  final draft = const PropertyDraft().obs;
  final currentStep = 1.obs;
  final isSubmitting = false.obs;
  final savedDrafts = <PropertyDraft>[].obs;
  final validationError = RxnString();

  final cities = <String>['Hyderabad', 'Bengaluru', 'Mumbai', 'Pune'].obs;
  final availableAmenities = <String>[
    'Parking',
    'Lift',
    'Security',
    'Power Backup',
    'Gym',
    'Pool',
    'AC',
    'Water Supply',
  ].obs;
  final furnishingOptions = <String>['Furnished', 'Semi', 'Unfurnished'].obs;

  @override
  void onInit() {
    super.onInit();
    loadOptionsFromApi();
  }

  Future<void> loadOptionsFromApi() async {
    try {
      final opts = await _repository.getOptions();
      if (opts['cities'] is List && (opts['cities'] as List).isNotEmpty) {
        cities.assignAll((opts['cities'] as List).map((e) => e.toString()).toList());
      }
      if (opts['amenityGroups'] is List) {
        final List<String> fetched = [];
        for (final group in opts['amenityGroups'] as List) {
          if (group is Map && group['items'] is List) {
            for (final item in group['items'] as List) {
              fetched.add(item.toString());
            }
          }
        }
        if (fetched.isNotEmpty) {
          availableAmenities.assignAll(fetched);
        }
      }
      if (opts['furnishing'] is List && (opts['furnishing'] as List).isNotEmpty) {
        furnishingOptions.assignAll((opts['furnishing'] as List).map((e) => e.toString()).toList());
      }
    } catch (_) {}
  }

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

  Future<void> publishListing() async {
    isSubmitting.value = true;
    try {
      final payload = {
        'type': draft.value.listingType == 'For rent' ? 'rent' : 'sell',
        'propertyType': draft.value.propertyType.toLowerCase(),
        'title': draft.value.summaryTitle,
        'city': draft.value.city,
        'location': draft.value.locality,
        'streetAddress': draft.value.locality,
        'price': num.tryParse(draft.value.monthlyRent.replaceAll(RegExp(r'\D'), '')) ?? 10000,
        'area': num.tryParse(draft.value.areaSqFt.replaceAll(RegExp(r'\D'), '')) ?? 1000,
        'beds': draft.value.bhk,
        'bathroom': draft.value.bathrooms,
        'furnishing': draft.value.furnishing.toLowerCase(),
        'description': draft.value.description,
        'amenities': draft.value.amenities.toList(),
        'images': draft.value.photos,
        'telephone': draft.value.contactPhone,
      };

      await _repository.createListing(payload);

      if (Get.isRegistered<ProfileController>()) {
        Get.find<ProfileController>().addUserListing(
          title: draft.value.summaryTitle,
          status: 'Under review',
        );
      }
    } catch (e) {
      debugPrint('[LISTING CONTROLLER] Publish error: $e');
    } finally {
      isSubmitting.value = false;
    }
  }

  void resetDraft() {
    draft.value = const PropertyDraft();
    currentStep.value = 1;
  }
}
