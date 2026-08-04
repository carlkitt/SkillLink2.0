import 'package:flutter/material.dart';

const String mapTileUrl =
    'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}@2x.png';
const int mapDefaultZoom = 13;
const int mapMaxNativeZoom = 19;
const int mapMaxZoom = 19;

class AppColors {
  static const Color bgPrimary = Color(0xFF0D0C14);
  static const Color surfacePrimary = Color(0xFF16151F);
  static const Color surfaceSecondary = Color(0xFF1E1D2A);
  static const Color border = Color(0xFF2A2838);
  static const Color accentPrimary = Color(0xFF534AB7);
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
  static const String cloudinaryUploadUrl =
      'https://api.cloudinary.com/v1_1/<your-cloud-name>/image/upload';
  static const String cloudinaryUploadPreset = '<your-unsigned-upload-preset>';
}
