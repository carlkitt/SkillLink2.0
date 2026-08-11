import 'dart:convert';
import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:http/http.dart' as http;
import '../providers/auth_provider.dart';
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
    try {
      final compressed = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        quality: 75,
        format: CompressFormat.jpeg,
      );

      if (compressed != null) {
        return File(compressed.path);
      }
    } on UnimplementedError catch (_) {
      // Platform implementation unavailable (e.g. Windows). Fall back to original file.
      print('Image compression not available on this platform; using original file.');
      return file;
    } catch (e) {
      // Any other compression error should not block upload; fall back to original file.
      print('Image compression failed: $e — using original file.');
      return file;
    }

    return file;
  }

  static Future<String> _uploadFile(File file) async {
    // Prefer server-side upload through the backend when available.
    final backendUrl = '${AppConfig.backendBaseUrl}/uploads';
    final useBackend = true;

    if (useBackend) {
      final uri = Uri.parse(backendUrl);
      final request = http.MultipartRequest('POST', uri);
      final authToken = AuthProvider.token;
      if (authToken != null && authToken.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $authToken';
      }
      request.files.add(await http.MultipartFile.fromPath('file', file.path));

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      print('Backend upload response status: ${response.statusCode}');
      print('Backend upload response body: $responseBody');

      if (response.statusCode != 200 && response.statusCode != 201) {
        // Fall back to direct Cloudinary upload if configured.
        print('Backend upload failed, will attempt direct Cloudinary upload.');
      } else {
        final decoded = jsonDecode(responseBody) as Map<String, dynamic>;
        final secureUrl = decoded['secure_url'] ?? decoded['secure_url'] ?? decoded['secureUrl'] ?? decoded['secureUrl'];
        if (secureUrl is String && secureUrl.isNotEmpty) return secureUrl;
      }
      // If we reached here, backend failed — fall through to direct Cloudinary.
    }

    if (AppConfig.cloudinaryUploadUrl.contains('/demo/') ||
        AppConfig.cloudinaryUploadPreset == 'ml_default' ||
        AppConfig.cloudinaryUploadUrl.contains('<your-') ||
        AppConfig.cloudinaryUploadPreset.contains('<your-')) {
      final seed = file.uri.pathSegments.isNotEmpty
          ? file.uri.pathSegments.last
          : DateTime.now().millisecondsSinceEpoch.toString();
      final placeholder =
          'https://api.dicebear.com/6.x/initials/png?seed=${Uri.encodeComponent(seed)}&backgroundColor=534AB7&color=ffffff';
      print('Warning: Cloudinary not configured. Using placeholder: $placeholder');
      return placeholder;
    }

    final request = http.MultipartRequest('POST', Uri.parse(AppConfig.cloudinaryUploadUrl));
    request.fields['upload_preset'] = AppConfig.cloudinaryUploadPreset;
    request.files.add(await http.MultipartFile.fromPath('file', file.path));

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();
    print('Cloudinary response status: ${response.statusCode}');
    print('Cloudinary response body: $responseBody');

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Cloudinary upload failed (${response.statusCode}): $responseBody');
    }

    try {
      final decoded = jsonDecode(responseBody) as Map<String, dynamic>;
      final secureUrl = decoded['secure_url'];
      if (secureUrl is! String || secureUrl.isEmpty) {
        throw Exception('Cloudinary response missing secure_url: $responseBody');
      }

      return secureUrl;
    } catch (e) {
      throw Exception('Failed to parse Cloudinary response: $e — body: $responseBody');
    }
  }
}
