/// Utilisateur authentifié (entité métier pure, sans dépendance technique).
class User {
  const User({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
  });

  final int id;
  final String email;
  final String fullName;
  final String role;

  /// Prénom pour les salutations (« Bonjour, Alex »).
  String get firstName {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return email.split('@').first;
    return trimmed.split(RegExp(r'\s+')).first;
  }

  /// Initiales pour l'avatar (« AD » pour « Alex Dupont »).
  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2);
    final letters = parts.map((part) => part[0].toUpperCase()).join();
    if (letters.isNotEmpty) return letters;
    return email.isEmpty ? '?' : email[0].toUpperCase();
  }

  @override
  bool operator ==(Object other) =>
      other is User &&
      other.id == id &&
      other.email == email &&
      other.fullName == fullName &&
      other.role == role;

  @override
  int get hashCode => Object.hash(id, email, fullName, role);
}
