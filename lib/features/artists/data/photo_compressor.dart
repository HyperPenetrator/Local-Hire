import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';

import '../domain/photo_model.dart';

class PhotoCompressException implements Exception {
  const PhotoCompressException(this.message);

  final String message;

  @override
  String toString() => 'PhotoCompressException: $message';
}

class PhotoCompressor {
  PhotoCompressor();

  static const int maxFullWidth = 1024;
  static const int maxFullHeight = 1024;
  static const int maxFullSizeKb = 120;
  static const int maxThumbWidth = 320;
  static const int maxThumbHeight = 320;
  static const int maxThumbSizeKb = 15;
  static const int hardLimitKb = 150;

  Future<CompressedPhoto> compress(Uint8List imageBytes) async {
    final fullBytes = await _compressToLimits(
      imageBytes,
      maxWidth: maxFullWidth,
      maxHeight: maxFullHeight,
      maxSizeKb: maxFullSizeKb,
      startQuality: 70,
      minQuality: 10,
    );

    if (fullBytes.length > hardLimitKb * 1024) {
      throw PhotoCompressException(
        'Could not compress photo under 150 KB. Please choose a smaller image.',
      );
    }

    final thumbBytes = await _compressToLimits(
      imageBytes,
      maxWidth: maxThumbWidth,
      maxHeight: maxThumbHeight,
      maxSizeKb: maxThumbSizeKb,
      startQuality: 60,
      minQuality: 10,
    );

    return CompressedPhoto(full: fullBytes, thumb: thumbBytes);
  }

  Future<Uint8List> _compressToLimits(
    Uint8List imageBytes, {
    required int maxWidth,
    required int maxHeight,
    required int maxSizeKb,
    required int startQuality,
    required int minQuality,
  }) async {
    var quality = startQuality;
    Uint8List? result;

    while (quality >= minQuality) {
      final compressed = await FlutterImageCompress.compressWithList(
        imageBytes,
        minWidth: maxWidth,
        minHeight: maxHeight,
        quality: quality,
        format: CompressFormat.webp,
        keepExif: false,
      );

      // ignore: unnecessary_null_comparison
      if (compressed != null && compressed.length <= maxSizeKb * 1024) {
        result = compressed;
        break;
      }

      quality -= 5;
    }

    if (result == null) {
      final compressed = await FlutterImageCompress.compressWithList(
        imageBytes,
        minWidth: maxWidth,
        minHeight: maxHeight,
        quality: minQuality,
        format: CompressFormat.webp,
        keepExif: false,
      );
      // ignore: unnecessary_null_comparison
      if (compressed != null) {
        result = compressed;
      }
    }

    // ignore: unnecessary_null_comparison, dead_code
    if (result == null) {
      throw PhotoCompressException('Failed to compress image');
    }

    return result;
  }
}
