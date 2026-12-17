import 'package:flutter/foundation.dart';
import 'package:kiraya_central/features/authentication/data/datasources/auth_remote_datasource.dart';
import 'package:kiraya_central/features/authentication/data/models/user_model.dart';
import 'package:kiraya_central/features/authentication/domain/entities/user.dart';
import 'package:kiraya_central/features/authentication/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({AuthRemoteDataSource? remoteDataSource})
      : _remoteDataSource = remoteDataSource ?? AuthRemoteDataSourceImpl();

  final AuthRemoteDataSource _remoteDataSource;

  @override
  Future<AppUser> login(String phone) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return AppUser(
      id: 'user-1',
      name: 'Raju',
      phone: '+91 $phone',
    );
  }

  @override
  Future<AppUser> verifyOtp(String phone, String otp) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return AppUser(
      id: 'user-1',
      name: 'Raju',
      phone: '+91 $phone',
    );
  }

  @override
  Future<AuthResponseModel> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      debugPrint('[AUTH REPO] Attempting loginWithEmail for $email');
      final result = await _remoteDataSource.loginWithEmail(
        email: email,
        password: password,
      );
      debugPrint('[AUTH REPO] Remote login succeeded. User ID: ${result.user.id}');
      return result;
    } catch (e) {
      debugPrint('[AUTH REPO] Remote login failed ($e). Rethrowing exception.');
      rethrow;
    }
  }

  @override
  Future<RegisterResponseModel> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    try {
      debugPrint('[AUTH REPO] Attempting register for $email');
      final result = await _remoteDataSource.register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
      );
      debugPrint('[AUTH REPO] Remote registration succeeded. User ID: ${result.id}');
      return result;
    } catch (e) {
      debugPrint('[AUTH REPO] Remote registration failed ($e). Rethrowing exception.');
      rethrow;
    }
  }

  @override
  Future<AuthResponseModel> loginWithGoogle(String idToken) async {
    try {
      debugPrint('[AUTH REPO] Attempting loginWithGoogle');
      final result = await _remoteDataSource.loginWithGoogle(idToken);
      debugPrint('[AUTH REPO] Remote Google login succeeded. User ID: ${result.user.id}');
      return result;
    } catch (e) {
      debugPrint('[AUTH REPO] Remote Google login failed ($e). Rethrowing exception.');
      rethrow;
    }
  }

  @override
  Future<AuthResponseModel?> refreshToken(String token) async {
    try {
      debugPrint('[AUTH REPO] Refreshing session token...');
      return await _remoteDataSource.refreshToken(token);
    } catch (e) {
      debugPrint('[AUTH REPO] Token refresh failed ($e).');
      return null;
    }
  }

  @override
  Future<bool> forgotPassword({required String email}) async {
    try {
      debugPrint('[AUTH REPO] Attempting forgotPassword for $email');
      return await _remoteDataSource.forgotPassword(email: email);
    } catch (e) {
      debugPrint('[AUTH REPO] Remote forgotPassword failed ($e). Rethrowing exception.');
      rethrow;
    }
  }

  @override
  Future<void> logout() async {
    try {
      debugPrint('[AUTH REPO] Attempting logout');
      await _remoteDataSource.logout();
    } catch (e) {
      debugPrint('[AUTH REPO] Logout error: $e');
    }
  }
}
