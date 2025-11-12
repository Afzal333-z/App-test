enum UserRole { customer, admin, servicemen }

extension UserRoleExtension on UserRole {
  String get name {
    switch (this) {
      case UserRole.customer:
        return 'customer';
      case UserRole.admin:
        return 'admin';
      case UserRole.servicemen:
        return 'servicemen';
    }
  }

  static UserRole fromString(String value) {
    switch (value) {
      case 'customer':
        return UserRole.customer;
      case 'admin':
        return UserRole.admin;
      case 'servicemen':
        return UserRole.servicemen;
      default:
        throw ArgumentError('Invalid user role: $value');
    }
  }
}

class User {
  final String id;
  final String email;
  final String name;
  final UserRole role;
  final String? phone;

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.phone,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'role': role.name,
      'phone': phone,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      name: json['name'],
      role: UserRoleExtension.fromString(json['role']),
      phone: json['phone'],
    );
  }
}

