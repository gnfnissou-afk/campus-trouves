/// Règles de validation des formulaires.
class Validators {
  const Validators._();

  static final RegExp _emailPattern = RegExp(
    r'^[\w\.\-+]+@([\w\-]+\.)+[\w\-]{2,}$',
  );

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'L\'email est obligatoire.';
    }
    if (!_emailPattern.hasMatch(text)) {
      return 'Adresse email invalide.';
    }
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) {
      return 'Le mot de passe est obligatoire.';
    }
    if (text.length < 6) {
      return 'Mot de passe trop court (6 caractères minimum).';
    }
    return null;
  }

  static String? displayName(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Le nom est obligatoire.';
    }
    if (text.length < 2) {
      return 'Le nom doit contenir au moins 2 caractères.';
    }
    return null;
  }

  static String? requiredText(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label est obligatoire.';
    }
    return null;
  }
}
