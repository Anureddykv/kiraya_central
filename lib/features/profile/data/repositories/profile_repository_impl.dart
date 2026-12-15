import 'package:kiraya_central/features/authentication/domain/entities/user.dart';

class ProfileRepositoryImpl {
  ProfileRepositoryImpl({dynamic apiClient});

  Future<AppUser> getProfile() async {
    return const AppUser(
      id: 'user-1',
      name: 'Raju',
      phone: '+91 98765 43210',
      email: 'raju@example.com',
    );
  }

  Future<AppUser> updateProfile(Map<String, dynamic> profileData) async {
    return AppUser(
      id: 'user-1',
      name: profileData['firstName'] ?? 'Raju',
      phone: profileData['phone'] ?? '+91 98765 43210',
      email: profileData['email'],
    );
  }
}
