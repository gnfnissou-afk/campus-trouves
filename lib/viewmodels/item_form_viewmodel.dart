import 'package:flutter/foundation.dart';

import '../core/utils/auth_error_mapper.dart';
import '../models/item_status.dart';
import '../models/lost_found_item.dart';
import '../repositories/image_storage_repository.dart';
import '../repositories/item_repository.dart';

class ItemFormViewModel extends ChangeNotifier {
  ItemFormViewModel({
    required this._items,
    required this._images,
    required this.ownerId,
    this.existing,
  });

  final ItemRepository _items;
  final ImageStorageRepository _images;
  final String ownerId;
  final LostFoundItem? existing;

  bool saving = false;
  String? error;
  String? localPhotoPath;
  String? remotePhotoUrl;

  bool get isEditing => existing != null;

  void setLocalPhoto(String path) {
    localPhotoPath = path;
    notifyListeners();
  }

  Future<bool> save({
    required String title,
    required String description,
    required String category,
    required String location,
    required ItemStatus status,
  }) async {
    saving = true;
    error = null;
    notifyListeners();
    try {
      var photoUrl = remotePhotoUrl ?? existing?.photoUrl;
      if (localPhotoPath != null) {
        photoUrl = await _images.upload(
          filePath: localPhotoPath!,
          folder: 'campus_trouves/items',
        );
        remotePhotoUrl = photoUrl;
      }

      if (existing == null) {
        await _items.add(
          LostFoundItem(
            id: '',
            ownerId: ownerId,
            title: title.trim(),
            description: description.trim(),
            category: category,
            location: location.trim(),
            status: status,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
            photoUrl: photoUrl,
          ),
        );
      } else {
        await _items.update(
          existing!.copyWith(
            title: title.trim(),
            description: description.trim(),
            category: category,
            location: location.trim(),
            status: status,
            photoUrl: photoUrl,
            updatedAt: DateTime.now(),
          ),
        );
      }
      return true;
    } catch (exception) {
      error = AuthErrorMapper.from(exception).message;
      return false;
    } finally {
      saving = false;
      notifyListeners();
    }
  }
}
