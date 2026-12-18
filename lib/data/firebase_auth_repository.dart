import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../core/config/app_config.dart';
import '../core/errors/app_exception.dart';
import '../core/utils/auth_error_mapper.dart';
import '../models/app_user.dart';
import '../repositories/auth_repository.dart';
import '../repositories/user_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    FirebaseAuth? auth,
    required this._users,
  }) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;
  final UserRepository _users;

  @override
  Stream<AppUser?> authStateChanges() {
    return _auth.authStateChanges().map(_mapUser);
  }

  @override
  AppUser? get currentUser => _mapUser(_auth.currentUser);

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = _requireUser(credential.user);
      await _users.upsert(user);
      return user;
    } catch (error) {
      throw AuthErrorMapper.from(error);
    }
  }

  @override
  Future<AppUser> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw const AppException('Inscription impossible.');
      }
      await firebaseUser.updateDisplayName(displayName.trim());
      await firebaseUser.sendEmailVerification();
      await firebaseUser.reload();
      final user = _requireUser(_auth.currentUser);
      await _users.upsert(user);
      return user;
    } catch (error) {
      throw AuthErrorMapper.from(error);
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } catch (error) {
      throw AuthErrorMapper.from(error);
    }
  }

  @override
  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AppException('Aucun compte connecté.');
    }
    try {
      await user.sendEmailVerification();
    } catch (error) {
      throw AuthErrorMapper.from(error);
    }
  }

  @override
  Future<AppUser?> reloadCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) {
      return null;
    }
    await user.reload();
    final refreshed = _mapUser(_auth.currentUser);
    if (refreshed != null) {
      await _users.upsert(refreshed);
    }
    return refreshed;
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        final provider = GoogleAuthProvider();
        final credential = await _auth.signInWithPopup(provider);
        final user = _requireUser(credential.user);
        await _users.upsert(user);
        return user;
      }

      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const AppException(
          'Google n\'a pas renvoyé de jeton. Vérifiez le client OAuth web.',
        );
      }
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final result = await _auth.signInWithCredential(credential);
      final user = _requireUser(result.user);
      await _users.upsert(user);
      return user;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        throw const AppException('Connexion Google annulée.');
      }
      throw AppException(
        error.description ?? 'Connexion Google impossible.',
      );
    } catch (error) {
      throw AuthErrorMapper.from(error);
    }
  }

  @override
  Future<void> signOut() async {
    if (!kIsWeb) {
      await GoogleSignIn.instance.signOut();
    }
    await _auth.signOut();
  }

  AppUser _requireUser(User? user) {
    final mapped = _mapUser(user);
    if (mapped == null) {
      throw const AppException('Session introuvable.');
    }
    return mapped;
  }

  AppUser? _mapUser(User? user) {
    if (user == null) {
      return null;
    }
    final name = (user.displayName ?? '').trim();
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: name.isEmpty ? (user.email ?? 'Étudiant') : name,
      photoUrl: user.photoURL,
      emailVerified: user.emailVerified || _signedInWithGoogle(user),
    );
  }

  bool _signedInWithGoogle(User user) {
    return user.providerData.any(
      (info) => info.providerId == 'google.com',
    );
  }
}

/// Initialise Google Sign-In une seule fois au démarrage.
Future<void> initializeGoogleSignIn() {
  return GoogleSignIn.instance.initialize(
    clientId: kIsWeb ? AppConfig.googleServerClientId : null,
    serverClientId: AppConfig.googleServerClientId,
  );
}
