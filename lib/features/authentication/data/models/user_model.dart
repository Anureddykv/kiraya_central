import 'package:kiraya_central/features/authentication/domain/entities/user.dart';

class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
  });

  final String id;
  final String name;
  final String email;
  final String? phone;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      if (phone != null) 'phone': phone,
    };
  }

  AppUser toEntity({UserRole role = UserRole.tenantOrBuyer}) {
    return AppUser(
      id: id,
      name: name.isEmpty ? email.split('@').first : name,
      phone: phone ?? '+91 98765 43210',
      email: email,
      role: role,
    );
  }
}

class AuthResponseModel {
  const AuthResponseModel({
    required this.token,
    required this.user,
  });

  final String token;
  final UserModel user;

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    final userData = json['user'] as Map<String, dynamic>? ?? {};
    return AuthResponseModel(
      token: json['token']?.toString() ?? '',
      user: UserModel.fromJson(userData),
    );
  }
}

class RegisterResponseModel {
  const RegisterResponseModel({
    required this.id,
    required this.email,
    this.token,
  });

  final String id;
  final String email;
  final String? token;

  factory RegisterResponseModel.fromJson(Map<String, dynamic> json) {
    return RegisterResponseModel(
      id: json['id']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      token: json['token']?.toString(),
    );
  }
}
