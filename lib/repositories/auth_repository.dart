import '../models/app_user.dart';

/// Contrat d'authentification. L'UI ne connaît pas Firebase.
abstract class AuthRepository {
  Stream<AppUser?> authStateChanges();

  AppUser? get currentUser;

  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  });

  Future<AppUser> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  });

  Future<void> sendPasswordReset(String email);

  Future<void> sendEmailVerification();

  Future<AppUser?> reloadCurrentUser();

  Future<AppUser> signInWithGoogle();

  Future<void> signOut();
}
