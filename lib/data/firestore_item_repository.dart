import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/lost_found_item.dart';
import '../repositories/item_repository.dart';

class FirestoreItemRepository implements ItemRepository {
  FirestoreItemRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _items =>
      _firestore.collection('items');

  @override
  Stream<List<LostFoundItem>> watchMine(String ownerId) {
    return _items.where('ownerId', isEqualTo: ownerId).snapshots().map((snap) {
      final items = snap.docs.map(LostFoundItem.fromDoc).toList();
      items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return items;
    });
  }

  @override
  Future<void> add(LostFoundItem item) async {
    await _items.add(item.toMap(isNew: true));
  }

  @override
  Future<void> update(LostFoundItem item) async {
    await _items.doc(item.id).update(item.toMap());
  }

  @override
  Future<void> delete(String id) async {
    await _items.doc(id).delete();
  }
}
