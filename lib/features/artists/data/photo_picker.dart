import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

class PhotoPickerException implements Exception {
  const PhotoPickerException(this.message);

  final String message;

  @override
  String toString() => 'PhotoPickerException: $message';
}

class PhotoPicker {
  PhotoPicker({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<Uint8List?> pickImage() async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 100,
        requestFullMetadata: false,
      );

      if (file == null) {
        return null;
      }

      final bytes = await file.readAsBytes();
      return bytes;
    } on Exception catch (e) {
      throw PhotoPickerException('Failed to pick image: $e');
    }
  }
}
