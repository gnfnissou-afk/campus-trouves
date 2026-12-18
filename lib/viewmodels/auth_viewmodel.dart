import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../models/app_user.dart';
import '../repositories/auth_repository.dart';

/// État d'authentification partagé par tous les écrans.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._auth) {
    _subscription = _auth.authStateChanges().listen((user) {
      _user = user;
      _ready = true;
      notifyListeners();
    }, onError: (Object error) {
      _ready = true;
      _error = error is AppException
          ? error.message
          : 'Session impossible à restaurer.';
      notifyListeners();
    });
  }

  final AuthRepository _auth;
  late final StreamSubscription<AppUser?> _subscription;

  AppUser? _user;
  bool _ready = false;
  bool _busy = false;
  String? _error;

  AppUser? get user => _user;
  bool get ready => _ready;
  bool get busy => _busy;
  String? get error => _error;
  bool get isSignedIn => _user != null;
  bool get needsEmailVerification =>
      _user != null && !_user!.emailVerified;

  Future<bool> signIn(String email, String password) {
    return _run(() => _auth.signInWithEmail(email: email, password: password));
  }

  Future<bool> register(String name, String email, String password) {
    return _run(
      () => _auth.registerWithEmail(
        email: email,
        password: password,
        displayName: name,
      ),
    );
  }

  Future<bool> signInWithGoogle() {
    return _run(_auth.signInWithGoogle);
  }

  Future<bool> sendPasswordReset(String email) async {
    _setBusy(true);
    try {
      await _auth.sendPasswordReset(email);
      _error = null;
      return true;
    } on AppException catch (error) {
      _error = error.message;
      return false;
    } finally {
      _setBusy(false);
    }
  }

  Future<bool> resendVerification() async {
    _setBusy(true);
    try {
      await _auth.sendEmailVerification();
      _error = null;
      return true;
    } on AppException catch (error) {
      _error = error.message;
      return false;
    } finally {
      _setBusy(false);
    }
  }

  Future<void> refreshUser() async {
    _setBusy(true);
    try {
      final refreshed = await _auth.reloadCurrentUser();
      if (refreshed != null) {
        _user = refreshed;
      }
      _error = null;
    } on AppException catch (error) {
      _error = error.message;
    } finally {
      _setBusy(false);
    }
  }

  Future<void> signOut() async {
    _setBusy(true);
    try {
      await _auth.signOut();
      _error = null;
    } on AppException catch (error) {
      _error = error.message;
    } finally {
      _setBusy(false);
    }
  }

  void clearError() {
    if (_error == null) {
      return;
    }
    _error = null;
    notifyListeners();
  }

  Future<bool> _run(Future<AppUser> Function() action) async {
    _setBusy(true);
    try {
      _user = await action();
      _error = null;
      return true;
    } on AppException catch (error) {
      _error = error.message;
      return false;
    } finally {
      _setBusy(false);
    }
  }

  void _setBusy(bool value) {
    _busy = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
