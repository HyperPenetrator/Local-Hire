import 'dart:typed_data';

import 'photo_model.dart';

abstract class PhotoRepository {
  Stream<List<Photo>> watchPhotos(String artistId);

  Future<void> addPhoto({
    required String artistId,
    required CompressedPhoto compressed,
    required int order,
  });

  Future<void> deletePhoto({
    required String artistId,
    required String photoId,
    required bool isCover,
    String? nextPhotoThumbBase64,
  });

  Future<void> reorderPhotos({
    required String artistId,
    required List<String> photoIdsInOrder,
  });

  Future<void> setCover({
    required String artistId,
    required String photoId,
    required Uint8List thumb,
  });

  Future<int> getPhotoCount(String artistId);
}
