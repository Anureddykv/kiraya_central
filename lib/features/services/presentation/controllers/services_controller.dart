import 'package:get/get.dart';
import 'package:kiraya_central/core/errors/error_handler.dart';
import 'package:kiraya_central/features/services/data/repositories/enquiry_repository_impl.dart';

class ServicesController extends GetxController {
  ServicesController({EnquiryRepositoryImpl? repository})
      : _repository = repository ?? EnquiryRepositoryImpl();

  final EnquiryRepositoryImpl _repository;

  final selectedServiceTitle = 'Property management'.obs;
  final callbackRequestedServices = <String>{}.obs;

  void selectService(String title) {
    selectedServiceTitle.value = title;
  }

  bool hasRequestedCallback(String title) =>
      callbackRequestedServices.contains(title);

  /// Returns what went wrong, or null once the team has the request.
  Future<String?> requestCallback(
    String title, {
    required String name,
    required String phone,
  }) async {
    try {
      await _repository.requestCallback(service: title, name: name, phone: phone);
      callbackRequestedServices.add(title);
      return null;
    } catch (e) {
      return messageFor(e, fallback: 'Could not send the request. Please try again.');
    }
  }
}
