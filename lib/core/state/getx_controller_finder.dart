import 'package:get/get.dart';

/// Resolves a GetX controller of type [T], lazily registering it via [creator]
/// when not yet registered (for example in isolated widget tests).
T findOrPutController<T extends GetxController>(T Function() creator) {
  if (Get.isRegistered<T>()) {
    return Get.find<T>();
  }
  return Get.put<T>(creator());
}
