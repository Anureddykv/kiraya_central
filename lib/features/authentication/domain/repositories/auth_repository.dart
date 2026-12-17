import 'package:kiraya_central/features/authentication/data/models/user_model.dart';
import 'package:kiraya_central/features/authentication/domain/entities/user.dart';

abstract class AuthRepository {
  Future<AppUser> login(String phone);
  Future<AppUser> verifyOtp(String phone, String otp);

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

  Future<AuthResponseModel?> refreshToken(String token);

  Future<bool> forgotPassword({required String email});

  Future<void> logout();
}
