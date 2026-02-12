import 'dart:typed_data';
import 'package:dio/dio.dart';

class CloudinaryService {
  final Dio _dio = Dio();
  final String cloudName = 'dre1hcks8';
  final String uploadPreset = 'flutter_upload';

  Future<String?> uploadImage(Uint8List bytes) async {
    try {
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(bytes, filename: 'profile.jpg'),
        'upload_preset': uploadPreset,
      });

      final response = await _dio.post(
        'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
        data: formData,
      );

      return response.data['secure_url'] as String?;
    } catch (e) {
      print('Cloudinary upload error: $e');
      return null;
    }
  }
}
