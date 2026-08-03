const String mapTileUrl = 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}@2x.png';
const int mapDefaultZoom = 13;
const int mapMaxNativeZoom = 19;
const int mapMaxZoom = 19;

class AppConfig {
  static const String backendBaseUrl = 'https://example.com/api';
  static const String signalingBaseUrl = 'https://example.com';
  static const String cloudinaryUploadUrl = 'https://api.cloudinary.com/v1_1/<your-cloud-name>/image/upload';
  static const String cloudinaryUploadPreset = '<your-unsigned-upload-preset>';
}
