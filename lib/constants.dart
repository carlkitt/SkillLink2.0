import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

const String mapTileUrl =
    'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png';
const int mapDefaultZoom = 15;
const int mapMaxNativeZoom = 19;
const int mapMaxZoom = 19;

class AppColors {
  static const Color bgPrimary = Color(0xFF0D0C14);
  static const Color surfacePrimary = Color(0xFF16151F);
  static const Color surfaceSecondary = Color(0xFF1E1D2A);
  static const Color border = Color(0xFF2A2838);
  static const Color accentPrimary = Color(0xFF534AB7);
  static const Color highlight = Color(0xFFB89EFF);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xB3FFFFFF);
  static const Color textHint = Color(0x8AFFFFFF);
}

class AppConfig {
  static const String backendBaseUrl = String.fromEnvironment(
    'BACKEND_URL',
    defaultValue: 'http://localhost:4000',
  );
  static const String signalingBaseUrl = 'http://localhost:4001';

  static String get cloudinaryUrlEnv {
    return dotenv.env['CLOUDINARY_URL'] ?? const String.fromEnvironment('CLOUDINARY_URL', defaultValue: '');
  }

  static String get cloudinaryUploadPreset {
    return dotenv.env['CLOUDINARY_UPLOAD_PRESET'] ?? const String.fromEnvironment('CLOUDINARY_UPLOAD_PRESET', defaultValue: 'skilllink');
  }

  static String get cloudinaryUploadUrl => _buildCloudinaryUploadUrl(cloudinaryUrlEnv);

  static String _buildCloudinaryUploadUrl(String env) {
    try {
      if (env.isNotEmpty && env.startsWith('cloudinary://')) {
        final at = env.lastIndexOf('@');
        if (at != -1 && at + 1 < env.length) {
          final cloudName = env.substring(at + 1);
          return 'https://api.cloudinary.com/v1_1/$cloudName/image/upload';
        }
      }
    } catch (_) {}

    return 'https://api.cloudinary.com/v1_1/<your-cloud-name>/image/upload';
  }
}
