import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import '../providers/auth_provider.dart';

import '../constants.dart';

class UploadService {
  static Future<String> pickAndUploadImage({required bool fromCamera}) async {
    final input = html.FileUploadInputElement();
    input.accept = 'image/*';
    input.multiple = false;
    input.click();

    final html.File? file = await input.onChange
        .first
        .then((_) => input.files != null && input.files!.isNotEmpty ? input.files!.first : null);

    if (file == null) {
      throw Exception('Image selection cancelled.');
    }

    final completer = Completer<Uint8List>();
    final reader = html.FileReader();

    reader.onLoadEnd.listen((_) {
      final result = reader.result;
      if (result is ByteBuffer) {
        completer.complete(Uint8List.view(result));
      } else if (result is Uint8List) {
        completer.complete(result);
      } else if (result is List<int>) {
        completer.complete(Uint8List.fromList(result));
      } else {
        completer.completeError(Exception('Failed to read selected image.'));
      }
    });

    reader.onError.listen((event) {
      completer.completeError(Exception('Failed to read selected image.'));
    });

    reader.readAsArrayBuffer(file);
    final bytes = await completer.future;
    return uploadImageBytes(bytes, fileName: file.name);
  }

  static Future<String> uploadImageBytes(
    List<int> bytes, {
    required String fileName,
  }) async {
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
      request.files.add(http.MultipartFile.fromBytes('file', bytes, filename: fileName));

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      print('Backend upload response status: ${response.statusCode}');
      print('Backend upload response body: $responseBody');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(responseBody) as Map<String, dynamic>;
        final secureUrl = decoded['secure_url'] ?? decoded['secureUrl'];
        if (secureUrl is String && secureUrl.isNotEmpty) return secureUrl;
      }
      // If backend failed, fall through to direct Cloudinary attempt below.
    }

    if (AppConfig.cloudinaryUploadUrl.contains('/demo/') ||
        AppConfig.cloudinaryUploadPreset == 'ml_default' ||
        AppConfig.cloudinaryUploadUrl.contains('<your-') ||
        AppConfig.cloudinaryUploadPreset.contains('<your-')) {
      final placeholder =
          'https://api.dicebear.com/6.x/initials/png?seed=${Uri.encodeComponent(fileName)}&backgroundColor=534AB7&color=ffffff';
      print('Warning: Cloudinary not configured. Using placeholder: $placeholder');
      return placeholder;
    }

    final request = http.MultipartRequest('POST', Uri.parse(AppConfig.cloudinaryUploadUrl));
    request.fields['upload_preset'] = AppConfig.cloudinaryUploadPreset;
    request.files.add(http.MultipartFile.fromBytes('file', bytes, filename: fileName));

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
