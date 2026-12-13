enum UserRole { tenantOrBuyer, owner }

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.role = UserRole.tenantOrBuyer,
  });

  final String id;
  final String name;
  final String phone;
  final String? email;
  final UserRole role;

  String get initial =>
      name.trim().isEmpty ? 'U' : name.trim()[0].toUpperCase();

  AppUser copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    UserRole? role,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      role: role ?? this.role,
    );
  }
}
