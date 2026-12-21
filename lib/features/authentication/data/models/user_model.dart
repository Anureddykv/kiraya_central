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
      phone: phone ?? '',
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

  Map<String, dynamic> toJson() => {'token': token, 'user': user.toJson()};
}

class RegisterResponseModel {
  const RegisterResponseModel({
    required this.id,
    required this.email,
  });

  final String id;
  final String email;

  factory RegisterResponseModel.fromJson(Map<String, dynamic> json) {
    return RegisterResponseModel(
      id: json['id']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
    );
  }
}
