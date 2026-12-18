/// Stockage des photos. L'implémentation actuelle est Cloudinary.
abstract class ImageStorageRepository {
  Future<String> upload({
    required String filePath,
    required String folder,
  });
}
