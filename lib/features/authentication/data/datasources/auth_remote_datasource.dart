import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/features/authentication/data/models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthResponseModel> loginWithEmail({
    required String email,
    required String password,
  });

  Future<RegisterResponseModel> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  });

  Future<AuthResponseModel> loginWithGoogle(String idToken);

  Future<AuthResponseModel> refreshToken(String token);

  Future<bool> forgotPassword({required String email});

  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({Dio? dio}) : _dio = dio ?? _createDioClient();

  final Dio _dio;

  static Dio _createDioClient() {
    final dio = Dio();
    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          request: true,
          requestHeader: true,
          requestBody: true,
          responseHeader: true,
          responseBody: true,
          error: true,
          logPrint: (obj) => debugPrint('[DIO AUTH] $obj'),
        ),
      );
    }
    return dio;
  }

  @override
  Future<AuthResponseModel> loginWithEmail({
    required String email,
    required String password,
  }) async {
    final url = AppConfig.instance.authLoginUrl;
    final payload = {
      'email': email.trim(),
      'password': password,
    };
    debugPrint('[AUTH DATASOURCE] Requesting LOGIN -> URL: $url | Payload: {email: ${email.trim()}}');
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        url,
        data: payload,
        options: Options(
          headers: {'Content-Type': 'application/json'},
        ),
      );
      debugPrint('[AUTH DATASOURCE] LOGIN SUCCESS -> Status: ${response.statusCode} | Body: ${response.data}');
      return AuthResponseModel.fromJson(response.data ?? {});
    } on DioException catch (e) {
      debugPrint('[AUTH DATASOURCE] LOGIN ERROR -> Status: ${e.response?.statusCode} | Error Data: ${e.response?.data}');
      final msg = _extractErrorMessage(e, 'Sign-in failed. Please check your credentials.');
      throw Exception(msg);
    }
  }

  @override
  Future<RegisterResponseModel> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final url = AppConfig.instance.registerUrl;
    final payload = {
      'firstName': firstName.trim(),
      'lastName': lastName.trim(),
      'email': email.trim(),
      'password': password,
    };
    debugPrint('[AUTH DATASOURCE] Requesting REGISTER -> URL: $url | Payload: $payload');
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        url,
        data: payload,
        options: Options(
          headers: {'Content-Type': 'application/json'},
        ),
      );
      debugPrint('[AUTH DATASOURCE] REGISTER SUCCESS -> Status: ${response.statusCode} | Body: ${response.data}');
      return RegisterResponseModel.fromJson(response.data ?? {});
    } on DioException catch (e) {
      debugPrint('[AUTH DATASOURCE] REGISTER ERROR -> Status: ${e.response?.statusCode} | Error Data: ${e.response?.data}');
      final msg = _extractErrorMessage(e, 'Registration failed. Please check your details.');
      throw Exception(msg);
    }
  }

  @override
  Future<AuthResponseModel> loginWithGoogle(String idToken) async {
    final url = AppConfig.instance.authGoogleUrl;
    debugPrint('[AUTH DATASOURCE] Requesting GOOGLE LOGIN -> URL: $url');
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        url,
        data: {'idToken': idToken},
        options: Options(
          headers: {'Content-Type': 'application/json'},
        ),
      );
      debugPrint('[AUTH DATASOURCE] GOOGLE LOGIN SUCCESS -> Status: ${response.statusCode}');
      return AuthResponseModel.fromJson(response.data ?? {});
    } on DioException catch (e) {
      debugPrint('[AUTH DATASOURCE] GOOGLE LOGIN ERROR -> Status: ${e.response?.statusCode}');
      final msg = _extractErrorMessage(e, 'Google sign-in failed.');
      throw Exception(msg);
    }
  }

  @override
  Future<AuthResponseModel> refreshToken(String token) async {
    final url = AppConfig.instance.authRefreshUrl;
    debugPrint('[AUTH DATASOURCE] Requesting REFRESH TOKEN -> URL: $url');
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        url,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
      );
      debugPrint('[AUTH DATASOURCE] REFRESH SUCCESS -> Status: ${response.statusCode}');
      return AuthResponseModel.fromJson(response.data ?? {});
    } on DioException catch (e) {
      debugPrint('[AUTH DATASOURCE] REFRESH ERROR -> Status: ${e.response?.statusCode}');
      final msg = _extractErrorMessage(e, 'Session expired.');
      throw Exception(msg);
    }
  }

  @override
  Future<bool> forgotPassword({required String email}) async {
    final url = AppConfig.instance.authForgotPasswordUrl;
    final payload = {'email': email.trim()};
    debugPrint('[AUTH DATASOURCE] Requesting FORGOT PASSWORD -> URL: $url | Payload: $payload');
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        url,
        data: payload,
        options: Options(
          headers: {'Content-Type': 'application/json'},
        ),
      );
      debugPrint('[AUTH DATASOURCE] FORGOT PASSWORD SUCCESS -> Status: ${response.statusCode} | Body: ${response.data}');
      return true;
    } on DioException catch (e) {
      debugPrint('[AUTH DATASOURCE] FORGOT PASSWORD ERROR -> Status: ${e.response?.statusCode} | Error Data: ${e.response?.data}');
      final msg = _extractErrorMessage(e, 'Could not send reset password email.');
      throw Exception(msg);
    }
  }

  String _extractErrorMessage(DioException e, String fallback) {
    if (e.response?.data is Map<String, dynamic>) {
      final data = e.response!.data as Map<String, dynamic>;
      if (data.containsKey('error') && data['error'] != null) {
        return data['error'].toString();
      }
    }
    if (e.response?.statusCode == 401) {
      return 'Invalid email or password.';
    }
    if (e.response?.statusCode == 409) {
      return 'An account with this email already exists.';
    }
    if (e.response?.statusCode == 429) {
      return 'Too many attempts. Please try again in a few minutes.';
    }
    if (e.response?.statusCode == 502) {
      return 'Email could not be sent. Please try again later.';
    }
    if (e.response?.statusCode == 503) {
      return 'Service unavailable. Please try again later.';
    }
    return fallback;
  }

  @override
  Future<void> logout() async {
    final url = '${AppConfig.instance.baseUrl}/api/mobile/v1/auth/logout';
    debugPrint('[AUTH DATASOURCE] Requesting LOGOUT -> URL: $url');
    try {
      await _dio.post<Map<String, dynamic>>(url);
    } catch (_) {}
  }
}
