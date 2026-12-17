import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kiraya_central/core/storage/secure_storage_service.dart';
import 'package:kiraya_central/features/authentication/data/models/user_model.dart';
import 'package:kiraya_central/features/authentication/data/repositories/auth_repository_impl.dart';
import 'package:kiraya_central/features/authentication/domain/entities/user.dart';
import 'package:kiraya_central/features/authentication/presentation/controllers/auth_controller.dart';

void main() {
  test('restores a saved session with its user role after restart', () async {
    final storage = _MemorySessionStorage();
    final firstController = AuthController(sessionStorage: storage);
    firstController.setRole(UserRole.owner);
    firstController.setFullName('Ananya Rao');
    firstController.setOtpCode('123456');

    expect(await firstController.verifyOtp(), isTrue);

    final restartedController = AuthController(sessionStorage: storage);
    expect(await restartedController.restoreSession(), isTrue);
    expect(restartedController.isLoggedIn.value, isTrue);
    expect(restartedController.currentUser.value?.name, 'Ananya Rao');
    expect(restartedController.currentUser.value?.role, UserRole.owner);
  });

  test('refreshes a saved token before restoring the session', () async {
    final storage = _MemorySessionStorage()
      ..session = jsonEncode({
        'token': 'old-token',
        'user': {
          'id': 'user-1',
          'name': 'Ananya',
          'phone': '+91 98765 43210',
          'email': 'ananya@example.com',
          'role': UserRole.owner.name,
        },
      });
    final repository = _FakeAuthRepository(
      AuthResponseModel(
        token: 'new-token',
        user: const UserModel(
          id: 'user-1',
          name: 'Ananya Rao',
          email: 'ananya@example.com',
          phone: '+91 98765 43210',
        ),
      ),
    );
    final controller = AuthController(
      authRepository: repository,
      sessionStorage: storage,
    );

    expect(await controller.restoreSession(), isTrue);
    expect(repository.refreshedToken, 'old-token');
    expect(controller.authToken.value, 'new-token');
    expect(controller.currentUser.value?.name, 'Ananya Rao');
    expect(jsonDecode(storage.session!)['token'], 'new-token');
  });

  test('stores a token returned by the registration API', () async {
    final storage = _MemorySessionStorage();
    final response = RegisterResponseModel.fromJson({
      'id': 'user-2',
      'email': 'ananya@example.com',
      'token': 'registration-token',
    });
    final controller = AuthController(
      authRepository: _FakeRegistrationAuthRepository(response),
      sessionStorage: storage,
    )
      ..setFullName('Ananya Rao')
      ..setEmail('ananya@example.com')
      ..setPassword('secure-password');

    expect(await controller.registerAccount(), isTrue);
    expect(controller.authToken.value, 'registration-token');
    expect(jsonDecode(storage.session!)['token'], 'registration-token');

    await controller.logout();
  });

  test('clears an expired session and requires login', () async {
    final storage = _MemorySessionStorage()
      ..session = jsonEncode({
        'token': 'expired-token',
        'user': {
          'id': 'user-1',
          'name': 'Ananya',
          'phone': '+91 98765 43210',
          'email': 'ananya@example.com',
          'role': UserRole.tenantOrBuyer.name,
        },
      });
    final controller = AuthController(
      authRepository: _FakeAuthRepository(null),
      sessionStorage: storage,
    );

    expect(await controller.restoreSession(), isFalse);
    expect(controller.isLoggedIn.value, isFalse);
    expect(controller.requiresLogin.value, isTrue);
    expect(storage.session, isNull);
  });

  test('logout removes the persisted session', () async {
    final storage = _MemorySessionStorage()
      ..session = jsonEncode({
        'token': null,
        'user': {
          'id': 'user-1',
          'name': 'Ananya',
          'phone': '+91 98765 43210',
          'email': 'ananya@example.com',
          'role': UserRole.tenantOrBuyer.name,
        },
      });
    final controller = AuthController(sessionStorage: storage);

    await controller.logout();

    expect(storage.session, isNull);
    expect(controller.isLoggedIn.value, isFalse);
    expect(controller.requiresLogin.value, isTrue);
  });
}

class _MemorySessionStorage extends SecureStorageService {
  String? session;

  @override
  Future<String?> readAuthSession() async => session;

  @override
  Future<void> writeAuthSession(String value) async {
    session = value;
  }

  @override
  Future<void> clearAuthSession() async {
    session = null;
  }
}

class _FakeAuthRepository extends AuthRepositoryImpl {
  _FakeAuthRepository(this.refreshedSession);

  final AuthResponseModel? refreshedSession;
  String? refreshedToken;

  @override
  Future<AuthResponseModel?> refreshToken(String token) async {
    refreshedToken = token;
    return refreshedSession;
  }
}

class _FakeRegistrationAuthRepository extends AuthRepositoryImpl {
  _FakeRegistrationAuthRepository(this.registrationResponse);

  final RegisterResponseModel registrationResponse;

  @override
  Future<RegisterResponseModel> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    return registrationResponse;
  }
}
