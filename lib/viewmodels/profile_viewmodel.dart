import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../core/utils/auth_error_mapper.dart';
import '../models/app_user.dart';
import '../repositories/image_storage_repository.dart';
import '../repositories/user_repository.dart';

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({
    required this._users,
    required this._images,
    FirebaseAuth? auth,
  }) : _auth = auth ?? FirebaseAuth.instance;

  final UserRepository _users;
  final ImageStorageRepository _images;
  final FirebaseAuth _auth;

  bool saving = false;
  String? error;
  String? success;

  Future<bool> save({
    required AppUser user,
    required String displayName,
    String? localPhotoPath,
  }) async {
    saving = true;
    error = null;
    success = null;
    notifyListeners();
    try {
      String? photoUrl = user.photoUrl;
      if (localPhotoPath != null) {
        photoUrl = await _images.upload(
          filePath: localPhotoPath,
          folder: 'campus_trouves/profiles',
        );
      }

      final name = displayName.trim();
      await _auth.currentUser?.updateDisplayName(name);
      if (photoUrl != null) {
        await _auth.currentUser?.updatePhotoURL(photoUrl);
      }
      await _auth.currentUser?.reload();
      await _users.updateProfile(
        uid: user.uid,
        displayName: name,
        photoUrl: photoUrl,
      );
      success = 'Profil mis à jour.';
      return true;
    } catch (exception) {
      error = AuthErrorMapper.from(exception).message;
      return false;
    } finally {
      saving = false;
      notifyListeners();
    }
  }

  void clearMessages() {
    error = null;
    success = null;
    notifyListeners();
  }
}
