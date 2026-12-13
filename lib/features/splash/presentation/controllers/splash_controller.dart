import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class SplashController extends GetxController {
  final isInitializing = true.obs;
  Timer? _timer;

  void scheduleNavigation(
    VoidCallback onComplete, {
    Duration delay = const Duration(milliseconds: 1600),
  }) {
    _timer?.cancel();
    _timer = Timer(delay, () {
      isInitializing.value = false;
      onComplete();
    });
  }

  void completeImmediately(VoidCallback onComplete) {
    _timer?.cancel();
    isInitializing.value = false;
    onComplete();
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
