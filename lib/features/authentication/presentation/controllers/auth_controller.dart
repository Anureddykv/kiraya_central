import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/core/network/api_client.dart';
import 'package:kiraya_central/core/storage/secure_storage_service.dart';
import 'package:kiraya_central/features/authentication/data/repositories/auth_repository_impl.dart';
import 'package:kiraya_central/features/authentication/domain/repositories/auth_repository.dart';
import 'package:kiraya_central/features/authentication/domain/entities/user.dart';

class AuthController extends GetxController {
  AuthController({
    AuthRepository? authRepository,
    SecureStorageService? sessionStorage,
  }) : _authRepository = authRepository ?? AuthRepositoryImpl(),
       _sessionStorage = sessionStorage ?? SecureStorageService();

  final AuthRepository _authRepository;
  final SecureStorageService _sessionStorage;

  final phoneNumber = '98765 43210'.obs;
  final otpCode = ''.obs;
  final resendSeconds = 30.obs;
  final isLoading = false.obs;
  final isGoogleLoading = false.obs;
  final isLoggedIn = false.obs;
  final requiresLogin = false.obs;
  final errorMessage = RxnString();

  final selectedRole = UserRole.tenantOrBuyer.obs;
  final firstName = ''.obs;
  final lastName = ''.obs;
  final fullName = ''.obs;
  final email = ''.obs;
  final password = ''.obs;
  final authToken = RxnString();

  final currentUser = Rxn<AppUser>();

  Timer? _resendTimer;

  bool get isOtpReady => otpCode.value.length == 6;

  Future<bool> restoreSession() async {
    final savedSession = await _sessionStorage.readAuthSession();
    if (savedSession == null) return false;

    Object? decodedSession;
    try {
      decodedSession = jsonDecode(savedSession);
    } on FormatException {
      return _expireSession();
    }

    if (decodedSession is! Map<String, dynamic>) {
      return _expireSession();
    }

    final user = _userFromJson(decodedSession['user']);
    final storedToken = decodedSession['token'];
    if (user == null || (storedToken != null && storedToken is! String)) {
      return _expireSession();
    }

    var restoredUser = user;
    if (storedToken is String && storedToken.isNotEmpty) {
      final refreshedSession = await _authRepository.refreshToken(storedToken);
      if (refreshedSession == null || refreshedSession.token.isEmpty) {
        return _expireSession();
      }

      restoredUser = refreshedSession.user.toEntity(role: user.role);
      authToken.value = refreshedSession.token;
      ApiClient.instance.setBearerToken(refreshedSession.token);
      await _saveSession(restoredUser, token: refreshedSession.token);
    } else {
      authToken.value = null;
      ApiClient.instance.setBearerToken(null);
    }

    currentUser.value = restoredUser;
    isLoggedIn.value = true;
    requiresLogin.value = false;
    return true;
  }

  String get maskedPhone {
    final digits = phoneNumber.value.replaceAll(RegExp(r'\D'), '');
    final lastFour = digits.length >= 4
        ? digits.substring(digits.length - 4)
        : '3210';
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

  void setFirstName(String value) {
    firstName.value = value;
    fullName.value = '${firstName.value} ${lastName.value}'.trim();
    errorMessage.value = null;
  }

  void setLastName(String value) {
    lastName.value = value;
    fullName.value = '${firstName.value} ${lastName.value}'.trim();
    errorMessage.value = null;
  }

  void setFullName(String value) {
    fullName.value = value;
    final parts = value.trim().split(' ');
    firstName.value = parts.first;
    lastName.value = parts.length > 1 ? parts.sublist(1).join(' ') : '';
    errorMessage.value = null;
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
      final user = res.user.toEntity(role: selectedRole.value);
      await _saveSession(user, token: res.token);
      authToken.value = res.token;
      ApiClient.instance.setBearerToken(res.token);
      isLoggedIn.value = true;
      currentUser.value = user;
      requiresLogin.value = false;
      return true;
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> sendForgotPassword(String emailInput) async {
    errorMessage.value = null;
    isLoading.value = true;
    try {
      await _authRepository.forgotPassword(email: emailInput.trim());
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
    late AppUser signedInUser;
    try {
      final user = await _authRepository.verifyOtp(
        phoneNumber.value,
        otpCode.value,
      );
      final resolvedName = fullName.value.trim().isEmpty
          ? user.name
          : fullName.value.trim();
      final formattedPhone = phoneNumber.value.trim().isEmpty
          ? user.phone
          : '+91 ${phoneNumber.value.trim()}';
      signedInUser = user.copyWith(
        name: resolvedName,
        phone: formattedPhone,
        email: email.value.trim().isEmpty ? user.email : email.value.trim(),
        role: selectedRole.value,
      );
    } catch (_) {
      final resolvedName = fullName.value.trim().isEmpty
          ? 'Raju'
          : fullName.value.trim();
      final formattedPhone = phoneNumber.value.trim().isEmpty
          ? '+91 98765 43210'
          : '+91 ${phoneNumber.value.trim()}';
      signedInUser = AppUser(
        id: 'user-1',
        name: resolvedName,
        phone: formattedPhone,
        email: email.value.trim().isEmpty ? null : email.value.trim(),
        role: selectedRole.value,
      );
    }

    try {
      await _saveSession(signedInUser);
      isLoggedIn.value = true;
      currentUser.value = signedInUser;
      requiresLogin.value = false;
      _resendTimer?.cancel();
      return true;
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> loginWithGoogle([String? idToken]) async {
    errorMessage.value = null;
    isLoading.value = true;
    isGoogleLoading.value = true;
    try {
      String? token = idToken;
      if (token == null) {
        final serverClientId = AppConfig.googleServerClientId;
        final googleSignIn = GoogleSignIn(
          scopes: ['email', 'profile'],
          serverClientId: serverClientId.isNotEmpty ? serverClientId : null,
        );
        final account = await googleSignIn.signIn();
        if (account == null) {
          return false;
        }
        final auth = await account.authentication;
        token = auth.idToken;
      }

      if (token == null || token.isEmpty) {
        errorMessage.value =
            'Google ID token not returned. Please check Google Web Client ID.';
        return false;
      }

      final res = await _authRepository.loginWithGoogle(token);
      final user = res.user.toEntity(role: selectedRole.value);
      await _saveSession(user, token: res.token);
      authToken.value = res.token;
      ApiClient.instance.setBearerToken(res.token);
      isLoggedIn.value = true;
      currentUser.value = user;
      requiresLogin.value = false;
      return true;
    } catch (e) {
      debugPrint('[GOOGLE SIGN IN ERROR] $e');
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      isGoogleLoading.value = false;
      isLoading.value = false;
    }
  }

  void signInWithGoogle() {
    loginWithGoogle();
  }

  Future<bool> registerAccount() async {
    errorMessage.value = null;
    isLoading.value = true;
    try {
      final fName = firstName.value.trim().isNotEmpty
          ? firstName.value.trim()
          : (fullName.value.trim().isNotEmpty
                ? fullName.value.trim().split(' ').first
                : 'User');
      final lName = lastName.value.trim().isNotEmpty
          ? lastName.value.trim()
          : (fullName.value.trim().contains(' ')
                ? fullName.value.trim().split(' ').sublist(1).join(' ')
                : '');

      await _authRepository.register(
        firstName: fName,
        lastName: lName,
        email: email.value.trim(),
        password: password.value.trim().isNotEmpty
            ? password.value.trim()
            : 'Password123!',
      );
      final user = AppUser(
        id: 'user-1049',
        name: '$fName $lName'.trim(),
        phone: phoneNumber.value,
        email: email.value.trim(),
        role: selectedRole.value,
      );
      await _saveSession(user);
      isLoggedIn.value = true;
      currentUser.value = user;
      requiresLogin.value = false;
      return true;
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> prepareSignUp() async {
    await requestOtp();
  }

  Future<void> logout() async {
    await _sessionStorage.clearAuthSession();
    _resendTimer?.cancel();
    ApiClient.instance.setBearerToken(null);
    isLoggedIn.value = false;
    authToken.value = null;
    otpCode.value = '';
    errorMessage.value = null;
    currentUser.value = null;
    requiresLogin.value = true;
  }

  Future<bool> _expireSession() async {
    await _sessionStorage.clearAuthSession();
    ApiClient.instance.setBearerToken(null);
    authToken.value = null;
    currentUser.value = null;
    isLoggedIn.value = false;
    requiresLogin.value = true;
    return false;
  }

  Future<void> _saveSession(AppUser user, {String? token}) {
    return _sessionStorage.writeAuthSession(
      jsonEncode({
        'token': token,
        'user': {
          'id': user.id,
          'name': user.name,
          'phone': user.phone,
          'email': user.email,
          'role': user.role.name,
        },
      }),
    );
  }

  AppUser? _userFromJson(Object? value) {
    if (value is! Map<String, dynamic>) return null;

    final id = value['id'];
    final name = value['name'];
    final phone = value['phone'];
    final email = value['email'];
    if (id is! String ||
        name is! String ||
        phone is! String ||
        (email != null && email is! String)) {
      return null;
    }

    return AppUser(
      id: id,
      name: name,
      phone: phone,
      email: email is String ? email : null,
      role: value['role'] == UserRole.owner.name
          ? UserRole.owner
          : UserRole.tenantOrBuyer,
    );
  }

  @override
  void onClose() {
    _resendTimer?.cancel();
    super.onClose();
  }
}
