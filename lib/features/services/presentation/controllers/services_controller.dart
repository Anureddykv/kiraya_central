import 'package:get/get.dart';

class ServicesController extends GetxController {
  final selectedServiceTitle = 'Property management'.obs;
  final callbackRequestedServices = <String>{}.obs;
  final isSubmitting = false.obs;

  void selectService(String title) {
    selectedServiceTitle.value = title;
  }

  bool hasRequestedCallback(String title) =>
      callbackRequestedServices.contains(title);

  void requestCallback(String title) {
    isSubmitting.value = true;
    callbackRequestedServices.add(title);
    isSubmitting.value = false;
  }
}
