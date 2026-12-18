import 'package:firebase_auth/firebase_auth.dart';

import '../errors/app_exception.dart';

/// Traduit les codes Firebase Auth en messages compréhensibles.
class AuthErrorMapper {
  const AuthErrorMapper._();

  static AppException from(Object error) {
    if (error is AppException) {
      return error;
    }
    if (error is FirebaseAuthException) {
      return AppException(_authMessage(error));
    }
    if (error is FirebaseException) {
      if (error.code == 'unavailable' || error.code == 'network-request-failed') {
        return const AppException(
          'Pas de connexion. Vérifiez votre réseau, puis réessayez.',
        );
      }
      return AppException('Erreur Firebase : ${error.message ?? error.code}');
    }
    return const AppException('Une erreur inattendue est survenue.');
  }

  static String _authMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'Cet email est déjà utilisé.';
      case 'invalid-email':
        return 'Adresse email invalide.';
      case 'weak-password':
        return 'Mot de passe trop court (6 caractères minimum).';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'Email ou mot de passe incorrect.';
      case 'user-disabled':
        return 'Ce compte a été désactivé.';
      case 'too-many-requests':
        return 'Trop de tentatives. Réessayez dans quelques minutes.';
      case 'network-request-failed':
        return 'Pas de connexion. Vérifiez votre réseau.';
      case 'operation-not-allowed':
        return 'Cette méthode de connexion n\'est pas activée.';
      default:
        return error.message ?? 'Connexion impossible (${error.code}).';
    }
  }
}
