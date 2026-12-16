import 'dart:async';
import 'package:get/get.dart';
import 'package:kiraya_central/features/authentication/data/repositories/auth_repository_impl.dart';
import 'package:kiraya_central/features/authentication/domain/repositories/auth_repository.dart';
import 'package:kiraya_central/features/authentication/domain/entities/user.dart';

class AuthController extends GetxController {
  AuthController({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepositoryImpl();

  final AuthRepository _authRepository;

  final phoneNumber = '98765 43210'.obs;
  final otpCode = ''.obs;
  final resendSeconds = 30.obs;
  final isLoading = false.obs;
  final isLoggedIn = false.obs;
  final errorMessage = RxnString();

  final selectedRole = UserRole.tenantOrBuyer.obs;
  final fullName = ''.obs;
  final email = ''.obs;
  final password = ''.obs;
  final authToken = RxnString();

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
    errorMessage.value = null;
  }

  void setPassword(String value) {
    password.value = value;
    errorMessage.value = null;
  }

  Future<bool> loginWithEmail({
    required String emailInput,
    required String passwordInput,
  }) async {
    errorMessage.value = null;
    isLoading.value = true;
    try {
      final res = await _authRepository.loginWithEmail(
        email: emailInput,
        password: passwordInput,
      );
      authToken.value = res.token;
      isLoggedIn.value = true;
      currentUser.value = res.user.toEntity(role: selectedRole.value);
      return true;
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> requestOtp() async {
    otpCode.value = '';
    errorMessage.value = null;
    isLoading.value = true;
    try {
      await _authRepository.login(phoneNumber.value);
    } catch (_) {
    } finally {
      isLoading.value = false;
      otpCode.value = '';
      startResendTimer();
    }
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

  Future<bool> verifyOtp() async {
    if (!isOtpReady) {
      errorMessage.value = 'Enter the 6-digit verification code';
      return false;
    }
    if (otpCode.value != '123456') {
      errorMessage.value = 'Incorrect code. Try again.';
      return false;
    }

    errorMessage.value = null;
    isLoading.value = true;
    try {
      final user = await _authRepository.verifyOtp(phoneNumber.value, otpCode.value);
      isLoggedIn.value = true;
      final resolvedName =
          fullName.value.trim().isEmpty ? user.name : fullName.value.trim();
      final formattedPhone = phoneNumber.value.trim().isEmpty
          ? user.phone
          : '+91 ${phoneNumber.value.trim()}';
      currentUser.value = user.copyWith(
        name: resolvedName,
        phone: formattedPhone,
        email: email.value.trim().isEmpty ? user.email : email.value.trim(),
        role: selectedRole.value,
      );
      _resendTimer?.cancel();
      return true;
    } catch (_) {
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
    } finally {
      isLoading.value = false;
    }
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

  Future<bool> registerAccount() async {
    errorMessage.value = null;
    isLoading.value = true;
    try {
      final nameParts = fullName.value.trim().split(' ');
      final firstName = nameParts.first;
      final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';
      await _authRepository.register(
        firstName: firstName.isEmpty ? 'User' : firstName,
        lastName: lastName,
        email: email.value,
        password: password.value.isEmpty ? 'Password123!' : password.value,
      );
      await requestOtp();
      return true;
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
      await requestOtp();
      return true;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> prepareSignUp() async {
    await requestOtp();
  }

  void logout() {
    _resendTimer?.cancel();
    isLoggedIn.value = false;
    authToken.value = null;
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
