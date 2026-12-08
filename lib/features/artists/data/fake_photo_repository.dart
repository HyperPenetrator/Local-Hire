import 'dart:async';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

import '../domain/photo_model.dart';
import '../domain/photo_repository.dart';

class FakePhotoRepository implements PhotoRepository {
  FakePhotoRepository({FakeFirebaseFirestore? firestore})
      : _firestore = firestore ?? FakeFirebaseFirestore();

  final FakeFirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _photosRef(String artistId) {
    return _firestore.collection('artists').doc(artistId).collection('photos');
  }

  DocumentReference<Map<String, dynamic>> _artistRef(String artistId) {
    return _firestore.collection('artists').doc(artistId);
  }

  @override
  Stream<List<Photo>> watchPhotos(String artistId) {
    return _photosRef(artistId)
        .orderBy('order')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Photo.fromMap(doc.id, artistId, doc.data()))
            .toList());
  }

  @override
  Future<void> addPhoto({
    required String artistId,
    required CompressedPhoto compressed,
    required int order,
  }) async {
    final count = await getPhotoCount(artistId);
    if (count >= 4) {
      throw Exception('Maximum 4 photos allowed');
    }

    final photoId = 'fake-photo-${DateTime.now().microsecondsSinceEpoch}';
    final batch = _firestore.batch();

    final photoRef = _photosRef(artistId).doc(photoId);
    batch.set(photoRef, {
      'order': order,
      'thumb': compressed.thumb,
      'full': compressed.full,
      'createdAt': FieldValue.serverTimestamp(),
    });

    if (order == 0) {
      final doc = await _artistRef(artistId).get();
      if (doc.exists) {
        batch.update(_artistRef(artistId), {
          'coverThumb': compressed.thumb,
        });
      } else {
        batch.set(_artistRef(artistId), {
          'coverThumb': compressed.thumb,
        }, SetOptions(merge: true));
      }
    }

    await batch.commit();
  }

  @override
  Future<void> deletePhoto({
    required String artistId,
    required String photoId,
    required bool isCover,
    String? nextPhotoThumbBase64,
  }) async {
    final batch = _firestore.batch();

    batch.delete(_photosRef(artistId).doc(photoId));

    // Reorder remaining photos to fill the gap
    final photosSnapshot = await _photosRef(artistId).orderBy('order').get();
    int newOrder = 0;
    for (final doc in photosSnapshot.docs) {
      if (doc.id != photoId) {
        batch.update(doc.reference, {'order': newOrder});
        newOrder++;
      }
    }

    if (isCover && nextPhotoThumbBase64 != null) {
      final thumbBytes = Uint8List.fromList(
        nextPhotoThumbBase64.codeUnits.map((c) => c).toList(),
      );
      batch.update(_artistRef(artistId), {
        'coverThumb': thumbBytes,
      });
    } else if (isCover && photosSnapshot.docs.length > 1) {
      // Find the new first photo (after deletion)
      final newFirstPhoto = photosSnapshot.docs.firstWhere(
        (doc) => doc.id != photoId,
        orElse: () => photosSnapshot.docs.first,
      );
      if (newFirstPhoto.id != photoId) {
        final thumb = (newFirstPhoto.data()['thumb'] as List).cast<int>();
        batch.update(_artistRef(artistId), {
          'coverThumb': Uint8List.fromList(thumb),
        });
      }
    }

    await batch.commit();
  }

  @override
  Future<void> reorderPhotos({
    required String artistId,
    required List<String> photoIdsInOrder,
  }) async {
    final batch = _firestore.batch();

    for (int i = 0; i < photoIdsInOrder.length; i++) {
      batch.update(_photosRef(artistId).doc(photoIdsInOrder[i]), {
        'order': i,
      });
    }

    if (photoIdsInOrder.isNotEmpty) {
      final firstPhotoDoc = await _photosRef(artistId)
          .doc(photoIdsInOrder[0])
          .get();
      if (firstPhotoDoc.exists) {
        final thumb = (firstPhotoDoc.data()!['thumb'] as List).cast<int>();
        batch.update(_artistRef(artistId), {
          'coverThumb': Uint8List.fromList(thumb),
        });
      }
    }

    await batch.commit();
  }

  @override
  Future<void> setCover({
    required String artistId,
    required String photoId,
    required Uint8List thumb,
  }) async {
    final batch = _firestore.batch();

    final photosSnapshot = await _photosRef(artistId).orderBy('order').get();
    final docs = photosSnapshot.docs;

    final coverIndex = docs.indexWhere((doc) => doc.id == photoId);
    if (coverIndex == -1) {
      throw ArgumentError('Photo not found');
    }

    if (coverIndex != 0) {
      final currentCoverDoc = docs[0];
      batch.update(currentCoverDoc.reference, {'order': coverIndex});
      batch.update(_photosRef(artistId).doc(photoId), {'order': 0});
    }

    batch.update(_artistRef(artistId), {
      'coverThumb': thumb,
    });

    await batch.commit();
  }

  @override
  Future<int> getPhotoCount(String artistId) async {
    final snapshot = await _photosRef(artistId).count().get();
    return snapshot.count ?? 0;
  }

  Future<void> seedPhotos(String artistId, List<Photo> photos) async {
    final batch = _firestore.batch();
    for (final photo in photos) {
      batch.set(_photosRef(artistId).doc(photo.id), photo.toMap());
    }
    await batch.commit();
  }
}
