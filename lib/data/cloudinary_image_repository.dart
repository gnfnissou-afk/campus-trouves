import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config/app_config.dart';
import '../core/errors/app_exception.dart';
import '../repositories/image_storage_repository.dart';

class CloudinaryImageRepository implements ImageStorageRepository {
  CloudinaryImageRepository({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  @override
  Future<String> upload({
    required String filePath,
    required String folder,
  }) async {
    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/${AppConfig.cloudinaryCloudName}/image/upload',
    );
    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = AppConfig.cloudinaryUploadPreset
      ..fields['folder'] = folder
      ..files.add(await http.MultipartFile.fromPath('file', filePath));

    final streamed = await _client.send(request);
    final body = await streamed.stream.bytesToString();
    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      throw const AppException(
        'Impossible d\'envoyer la photo. Vérifiez votre connexion.',
      );
    }
    final json = jsonDecode(body) as Map<String, dynamic>;
    final url = json['secure_url'] as String?;
    if (url == null || url.isEmpty) {
      throw const AppException('Cloudinary n\'a pas renvoyé d\'URL.');
    }
    return url;
  }
}
