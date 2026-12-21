import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/core/constants/storage_keys.dart';
import 'package:kiraya_central/core/errors/error_handler.dart';
import 'package:kiraya_central/core/network/api_client.dart';
import 'package:kiraya_central/core/storage/secure_storage_service.dart';
import 'package:kiraya_central/features/authentication/data/models/user_model.dart';
import 'package:kiraya_central/features/authentication/data/repositories/auth_repository_impl.dart';
import 'package:kiraya_central/features/authentication/domain/repositories/auth_repository.dart';
import 'package:kiraya_central/features/authentication/domain/entities/user.dart';

class AuthController extends GetxController {
  AuthController({
    AuthRepository? authRepository,
    ApiClient? apiClient,
    this._storage = const SecureStorageService(),
  })  : _authRepository = authRepository ?? AuthRepositoryImpl(),
        _api = apiClient ?? ApiClient.instance;

  final AuthRepository _authRepository;
  final ApiClient _api;
  final SecureStorageService _storage;

  final isLoading = false.obs;
  final isLoggedIn = false.obs;
  final errorMessage = RxnString();

  final selectedRole = UserRole.tenantOrBuyer.obs;
  final firstName = ''.obs;
  final lastName = ''.obs;
  final email = ''.obs;
  final password = ''.obs;

  final currentUser = Rxn<AppUser>();

  @override
  void onInit() {
    super.onInit();
    _api.onUnauthorized = () {
      if (isLoggedIn.value) logout();
    };
  }

  void setRole(UserRole role) {
    selectedRole.value = role;
  }

  void setFirstName(String value) {
    firstName.value = value;
    errorMessage.value = null;
  }

  void setLastName(String value) {
    lastName.value = value;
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

  /// Signs back in from the last visit. The saved session is used straight away
  /// and renewed in the background, so opening the app never waits on the network
  /// and works offline; a refused token signs out (see [onInit]).
  Future<void> restoreSession() async {
    final saved = await _storage.read(StorageKeys.session);
    if (saved == null) return;
    final session = AuthResponseModel.fromJson(saved);
    if (session.token.isEmpty) return;
    _use(session);
    unawaited(
      _authRepository.refreshToken().then<void>((fresh) async {
        // Only the token changes: the profile may have filled in the phone by now.
        if (currentUser.value?.id != session.user.id) return;
        _api.setBearerToken(fresh.token);
        await _storage.write(StorageKeys.session, fresh.toJson());
      }).catchError((Object _) {}),
    );
  }

  void _use(AuthResponseModel session) {
    _api.setBearerToken(session.token);
    currentUser.value = session.user.toEntity(role: selectedRole.value);
    isLoggedIn.value = true;
  }

  Future<void> _start(AuthResponseModel session) async {
    _use(session);
    await _storage.write(StorageKeys.session, session.toJson());
  }

  Future<bool> _run(Future<void> Function() work, String fallback) async {
    errorMessage.value = null;
    isLoading.value = true;
    try {
      await work();
      return true;
    } catch (e) {
      errorMessage.value = messageFor(e, fallback: fallback);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> loginWithEmail({
    required String emailInput,
    required String passwordInput,
  }) =>
      _run(() async {
        await _start(
          await _authRepository.loginWithEmail(
            email: emailInput,
            password: passwordInput,
          ),
        );
        password.value = '';
      }, 'Sign-in failed. Please try again.');

  Future<bool> sendForgotPassword(String emailInput) => _run(
        () => _authRepository.forgotPassword(email: emailInput),
        'Could not send the reset email. Please try again.',
      );

  /// Creates the account, then signs in with it: sign-up itself returns no token.
  Future<bool> registerAccount() => _run(() async {
        await _authRepository.register(
          firstName: firstName.value,
          lastName: lastName.value,
          email: email.value,
          password: password.value,
        );
        await _start(
          await _authRepository.loginWithEmail(
            email: email.value,
            password: password.value,
          ),
        );
        password.value = '';
      }, 'Could not create the account. Please try again.');

  GoogleSignIn get _google => GoogleSignIn(
        scopes: ['email', 'profile'],
        // Android finds its own by package name; iOS has to be told.
        clientId: defaultTargetPlatform == TargetPlatform.iOS
            ? AppConfig.googleIosClientId
            : null,
        serverClientId: AppConfig.googleServerClientId,
      );

  /// False with no message when the user closes Google's account picker.
  Future<bool> loginWithGoogle() async {
    var cancelled = false;
    final ok = await _run(() async {
      final account = await _google.signIn();
      if (account == null) {
        cancelled = true;
        return;
      }
      final idToken = (await account.authentication).idToken;
      if (idToken == null) throw StateError('Google returned no ID token');
      await _start(await _authRepository.loginWithGoogle(idToken));
    }, 'Google sign-in failed. Please try again.');
    return ok && !cancelled;
  }

  void logout() {
    isLoggedIn.value = false;
    currentUser.value = null;
    errorMessage.value = null;
    password.value = '';
    _api.setBearerToken(null);
    unawaited(_storage.delete(StorageKeys.session));
    // So the next Google sign-in asks which account to use.
    unawaited(
      _google.signOut().then<void>((_) {}).catchError((Object e) {
        debugPrint('[AUTH] Google sign-out: ${e.runtimeType}');
      }),
    );
  }
}
