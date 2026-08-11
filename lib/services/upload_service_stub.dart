class UploadService {
  static Future<String> pickAndUploadImage({required bool fromCamera}) async {
    throw UnsupportedError('Image picking is not supported on this platform.');
  }

  static Future<String> uploadImageBytes(
    List<int> bytes, {
    required String fileName,
  }) async {
    throw UnsupportedError('Image upload is not supported on this platform.');
  }
}
