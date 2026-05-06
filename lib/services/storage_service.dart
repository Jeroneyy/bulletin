import 'dart:convert';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';

/// Service for picking, compressing, and encoding images to base64.
class StorageService {
  final ImagePicker _picker = ImagePicker();

  /// Pick an image from gallery and return as base64 data URI.
  Future<String?> pickAndEncodeImage({
    double maxWidth = 800,
    double maxHeight = 600,
    int quality = 70,
  }) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        imageQuality: quality,
      );

      if (file == null) return null;

      final Uint8List bytes = await file.readAsBytes();

      // Determine MIME type from extension
      final ext = file.name.split('.').last.toLowerCase();
      String mimeType;
      switch (ext) {
        case 'png':
          mimeType = 'image/png';
          break;
        case 'gif':
          mimeType = 'image/gif';
          break;
        case 'webp':
          mimeType = 'image/webp';
          break;
        default:
          mimeType = 'image/jpeg';
      }

      final base64String = base64Encode(bytes);
      return 'data:$mimeType;base64,$base64String';
    } catch (e) {
      return null;
    }
  }

  /// Decode a base64 data URI to bytes for display.
  static Uint8List? decodeBase64Image(String? dataUri) {
    if (dataUri == null || dataUri.isEmpty) return null;
    try {
      final base64String = dataUri.split(',').last;
      return base64Decode(base64String);
    } catch (e) {
      return null;
    }
  }
}
