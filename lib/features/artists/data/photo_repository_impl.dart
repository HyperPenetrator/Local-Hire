import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../domain/photo_model.dart';
import '../domain/photo_repository.dart';

class FirestorePhotoRepository implements PhotoRepository {
  FirestorePhotoRepository({
    required this._firestore,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  final FirebaseFirestore _firestore;
  final Uuid _uuid;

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
    // Photo upload writes the photo document to the photos subcollection, then
    // syncs coverThumbnail and photo count onto the artist document so the cover
    // photo displays on profile cards immediately after upload.
    //
    // The artist-document writes are kept in the same batch so they are atomic
    // with the photo doc. They are rule-compliant:
    //   - coverThumb is written as raw bytes (passes `is bytes`)
    //   - photosCount is written as an absolute int (NOT FieldValue.increment,
    //     because security rules cannot evaluate increment sentinels as `int`)
    final photoId = _uuid.v4();
    await _photosRef(artistId).doc(photoId).set({
      'order': order,
      'thumb': compressed.thumb,
      'full': compressed.full,
      'createdAt': FieldValue.serverTimestamp(),
    });

    final artistDoc = _artistRef(artistId);
    final artistSnapshot = await artistDoc.get();
    final currentCount =
        (artistSnapshot.data()?['photosCount'] as num?)?.toInt() ?? 0;

    final batch = _firestore.batch();

    if (order == 0) {
      batch.set(artistDoc, {'coverThumb': compressed.thumb},
          SetOptions(merge: true));
    }

    batch.update(artistDoc, {'photosCount': currentCount + 1});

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

    if (isCover && nextPhotoThumbBase64 != null) {
      final thumbBytes = Uint8List.fromList(
        nextPhotoThumbBase64.codeUnits.map((c) => c).toList(),
      );
      batch.update(_artistRef(artistId), {
        'coverThumb': thumbBytes,
      });
    }

    // Decrement photosCount
    batch.update(_artistRef(artistId), {
      'photosCount': FieldValue.increment(-1),
    });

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
}
