import 'dart:convert';

/// Lecture (sans vérification de signature) des claims d'un JWT,
/// utilisée uniquement pour savoir si une session locale est encore valide.
abstract final class JwtDecoder {
  /// Date d'expiration (`exp`) du jeton, ou `null` si illisible.
  static DateTime? expiry(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return null;
    try {
      final payload = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final claims = jsonDecode(payload);
      final exp = claims is Map<String, dynamic> ? claims['exp'] : null;
      if (exp is! num) return null;
      return DateTime.fromMillisecondsSinceEpoch(
        (exp * 1000).toInt(),
        isUtc: true,
      );
    } on FormatException {
      return null;
    }
  }

  /// Un jeton illisible est considéré comme expiré. [leeway] anticipe
  /// l'expiration pour éviter un 401 juste après l'ouverture de l'app.
  static bool isExpired(
    String token, {
    DateTime? now,
    Duration leeway = const Duration(seconds: 30),
  }) {
    final exp = expiry(token);
    if (exp == null) return true;
    return !(now ?? DateTime.now().toUtc()).add(leeway).isBefore(exp);
  }
}
