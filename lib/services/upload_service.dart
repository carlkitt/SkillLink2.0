import 'dart:convert';
import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../constants.dart';

class UploadService {
  static final ImagePicker _picker = ImagePicker();

  static Future<String> pickAndUploadImage({required bool fromCamera}) async {
    final pickedFile = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 80,
    );
    if (pickedFile == null) {
      throw Exception('Image selection cancelled.');
    }

    final compressedFile = await _compressImage(File(pickedFile.path));
    return await _uploadFile(compressedFile);
  }

  static Future<File> _compressImage(File file) async {
    final targetPath = '${file.parent.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
    final compressed = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality: 75,
      format: CompressFormat.jpeg,
    );

    if (compressed != null) {
      return File(compressed.path);
    }

    return file;
  }

  static Future<String> _uploadFile(File file) async {
    if (AppConfig.cloudinaryUploadUrl.contains('/demo/') ||
        AppConfig.cloudinaryUploadPreset == 'ml_default' ||
        AppConfig.cloudinaryUploadUrl.contains('<your-') ||
        AppConfig.cloudinaryUploadPreset.contains('<your-')) {
      throw Exception(
          'Cloudinary upload is not configured. Set AppConfig.cloudinaryUploadUrl and cloudinaryUploadPreset in lib/constants.dart.');
    }

    final request = http.MultipartRequest('POST', Uri.parse(AppConfig.cloudinaryUploadUrl));
    request.fields['upload_preset'] = AppConfig.cloudinaryUploadPreset;
    request.files.add(await http.MultipartFile.fromPath('file', file.path));

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Cloudinary upload failed (${response.statusCode}).');
    }

    final decoded = jsonDecode(responseBody) as Map<String, dynamic>;
    final secureUrl = decoded['secure_url'];
    if (secureUrl is! String || secureUrl.isEmpty) {
      throw Exception('Cloudinary response missing secure_url.');
    }

    return secureUrl;
  }
}
