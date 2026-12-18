import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import '../repositories/user_repository.dart';

class FirestoreUserRepository implements UserRepository {
  FirestoreUserRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  @override
  Future<void> upsert(AppUser user) async {
    await _users.doc(user.uid).set(
      {
        ...user.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  @override
  Stream<AppUser?> watch(String uid) {
    return _users.doc(uid).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) {
        return null;
      }
      return AppUser.fromMap(doc.id, doc.data()!);
    });
  }

  @override
  Future<void> updateProfile({
    required String uid,
    required String displayName,
    String? photoUrl,
  }) async {
    await _users.doc(uid).set(
      {
        'displayName': displayName.trim(),
        'photoUrl': ?photoUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }
}
