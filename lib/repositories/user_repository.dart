import '../models/app_user.dart';

/// Accès au profil stocké dans Firestore.
abstract class UserRepository {
  Future<void> upsert(AppUser user);

  Stream<AppUser?> watch(String uid);

  Future<void> updateProfile({
    required String uid,
    required String displayName,
    String? photoUrl,
  });
}
