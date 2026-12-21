import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/core/network/api_client.dart';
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

  /// Swaps the token the client is already sending for a fresh one.
  Future<AuthResponseModel> refreshToken();

  Future<void> forgotPassword({required String email});
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({ApiClient? apiClient})
      : _api = apiClient ?? ApiClient.instance;

  final ApiClient _api;

  Future<Map<String, dynamic>> _post(String url, [Map<String, dynamic>? body]) async =>
      (await _api.post<Map<String, dynamic>>(url, data: body)).data ?? {};

  @override
  Future<AuthResponseModel> loginWithEmail({
    required String email,
    required String password,
  }) async =>
      AuthResponseModel.fromJson(
        await _post(AppConfig.instance.authLoginUrl, {
          'email': email.trim(),
          'password': password,
        }),
      );

  @override
  Future<RegisterResponseModel> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async =>
      RegisterResponseModel.fromJson(
        await _post(AppConfig.instance.registerUrl, {
          'firstName': firstName.trim(),
          'lastName': lastName.trim(),
          'email': email.trim(),
          'password': password,
        }),
      );

  @override
  Future<AuthResponseModel> loginWithGoogle(String idToken) async =>
      AuthResponseModel.fromJson(
        await _post(AppConfig.instance.authGoogleUrl, {'idToken': idToken}),
      );

  @override
  Future<AuthResponseModel> refreshToken() async =>
      AuthResponseModel.fromJson(await _post(AppConfig.instance.authRefreshUrl));

  @override
  Future<void> forgotPassword({required String email}) =>
      _post(AppConfig.instance.authForgotPasswordUrl, {'email': email.trim()});
}
