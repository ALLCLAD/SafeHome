import '../../domain/entities/user.dart';

/// Représentation sérialisable de [User] (DTO `AuthResponse` du backend).
class UserModel extends User {
  const UserModel({
    required super.id,
    required super.email,
    required super.fullName,
    required super.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] as num).toInt(),
      email: json['email'] as String,
      fullName: (json['fullName'] as String?) ?? '',
      role: (json['role'] as String?) ?? 'ROLE_USER',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'fullName': fullName,
    'role': role,
  };
}
