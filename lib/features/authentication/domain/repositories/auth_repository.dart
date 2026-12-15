import 'package:kiraya_central/features/authentication/domain/entities/user.dart';

abstract class AuthRepository {
  Future<AppUser> login(String phone);
  Future<AppUser> verifyOtp(String phone, String otp);
  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  });
}
