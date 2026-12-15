/// Validateurs de formulaire réutilisables (messages en français).
abstract final class Validators {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? required(
    String? value, {
    String message = 'Ce champ est requis',
  }) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }

  static String? email(String? value) {
    final missing = required(value, message: "L'adresse email est requise");
    if (missing != null) return missing;
    if (!_emailPattern.hasMatch(value!.trim())) {
      return "Format d'adresse email invalide";
    }
    return null;
  }

  static String? password(String? value) =>
      required(value, message: 'Le mot de passe est requis');
}
