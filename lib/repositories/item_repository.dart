import '../models/lost_found_item.dart';

/// CRUD des objets de l'utilisateur connecté.
abstract class ItemRepository {
  Stream<List<LostFoundItem>> watchMine(String ownerId);

  Future<void> add(LostFoundItem item);

  Future<void> update(LostFoundItem item);

  Future<void> delete(String id);
}
