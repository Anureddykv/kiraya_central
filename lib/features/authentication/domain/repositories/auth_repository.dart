import 'package:kiraya_central/features/authentication/data/models/user_model.dart';

abstract class AuthRepository {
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

  Future<AuthResponseModel> refreshToken();

  Future<void> forgotPassword({required String email});
}
