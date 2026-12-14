import 'dart:async';
import 'package:get/get.dart';
import 'package:kiraya_central/features/authentication/domain/entities/user.dart';

class AuthController extends GetxController {
  final phoneNumber = '98765 43210'.obs;
  final otpCode = ''.obs;
  final resendSeconds = 30.obs;
  final isLoading = false.obs;
  final isLoggedIn = false.obs;
  final errorMessage = RxnString();

  final selectedRole = UserRole.tenantOrBuyer.obs;
  final fullName = ''.obs;
  final email = ''.obs;

  final currentUser = Rxn<AppUser>();

  Timer? _resendTimer;

  bool get isOtpReady => otpCode.value.length == 6;

  String get maskedPhone {
    final digits = phoneNumber.value.replaceAll(RegExp(r'\D'), '');
    final lastFour =
        digits.length >= 4 ? digits.substring(digits.length - 4) : '3210';
    return '+91 ·· ····· $lastFour';
  }

  void setPhoneNumber(String value) {
    phoneNumber.value = value;
    errorMessage.value = null;
  }

  void setOtpCode(String value) {
    otpCode.value = value;
    errorMessage.value = null;
  }

  void setRole(UserRole role) {
    selectedRole.value = role;
  }

  void setFullName(String value) {
    fullName.value = value;
  }

  void setEmail(String value) {
    email.value = value;
  }

  void requestOtp() {
    errorMessage.value = null;
    otpCode.value = '';
    startResendTimer();
  }

  void startResendTimer() {
    _resendTimer?.cancel();
    resendSeconds.value = 30;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendSeconds.value <= 1) {
        resendSeconds.value = 0;
        timer.cancel();
      } else {
        resendSeconds.value -= 1;
      }
    });
  }

  void resendOtp() {
    if (resendSeconds.value > 0) return;
    requestOtp();
  }

  bool verifyOtp() {
    if (!isOtpReady) {
      errorMessage.value = 'Enter the 6-digit verification code';
      return false;
    }
    if (otpCode.value != '123456') {
      errorMessage.value = 'Incorrect code. Try again.';
      return false;
    }
    errorMessage.value = null;
    isLoggedIn.value = true;
    final resolvedName =
        fullName.value.trim().isEmpty ? 'Raju' : fullName.value.trim();
    final formattedPhone = phoneNumber.value.trim().isEmpty
        ? '+91 98765 43210'
        : '+91 ${phoneNumber.value.trim()}';
    currentUser.value = AppUser(
      id: 'user-1',
      name: resolvedName,
      phone: formattedPhone,
      email: email.value.trim().isEmpty ? null : email.value.trim(),
      role: selectedRole.value,
    );
    _resendTimer?.cancel();
    return true;
  }

  void signInWithGoogle() {
    errorMessage.value = null;
    isLoggedIn.value = true;
    currentUser.value = const AppUser(
      id: 'user-1',
      name: 'Raju',
      phone: '+91 98765 43210',
      role: UserRole.tenantOrBuyer,
    );
  }

  void prepareSignUp() {
    errorMessage.value = null;
    requestOtp();
  }

  void logout() {
    _resendTimer?.cancel();
    isLoggedIn.value = false;
    otpCode.value = '';
    errorMessage.value = null;
    currentUser.value = null;
  }

  @override
  void onClose() {
    _resendTimer?.cancel();
    super.onClose();
  }
}
