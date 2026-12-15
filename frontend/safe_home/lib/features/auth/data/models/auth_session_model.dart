import 'user_model.dart';

/// Session renvoyée par `POST /api/auth/login` : jeton JWT + profil.
class AuthSessionModel {
  const AuthSessionModel({required this.token, required this.user});

  /// `data` de `ApiResponse<AuthResponse>` :
  /// `{ token, type, id, email, fullName, role }`.
  factory AuthSessionModel.fromJson(Map<String, dynamic> json) {
    final token = json['token'];
    if (token is! String || token.isEmpty) {
      throw const FormatException('Jeton absent de la réponse.');
    }
    return AuthSessionModel(token: token, user: UserModel.fromJson(json));
  }

  final String token;
  final UserModel user;
}
