import 'package:kiraya_central/features/authentication/domain/entities/user.dart';
import 'package:kiraya_central/features/authentication/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({dynamic apiClient});

  @override
  Future<AppUser> login(String phone) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return AppUser(
      id: 'user-1',
      name: 'Raju',
      phone: '+91 $phone',
    );
  }

  @override
  Future<AppUser> verifyOtp(String phone, String otp) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return AppUser(
      id: 'user-1',
      name: 'Raju',
      phone: '+91 $phone',
    );
  }

  @override
  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
  }
}
