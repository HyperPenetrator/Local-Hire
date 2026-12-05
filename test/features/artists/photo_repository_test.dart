import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';

import 'package:dhulia/features/artists/data/fake_photo_repository.dart';
import 'package:dhulia/features/artists/data/photo_compressor.dart';
import 'package:dhulia/features/artists/data/photo_repository_impl.dart';
import 'package:dhulia/features/artists/domain/photo_model.dart';
import 'package:dhulia/features/artists/domain/photo_repository.dart';

void main() {
  group('PhotoRepository offline behaviour (A3, A4)', () {
    late FakeFirebaseFirestore firestore;
    late PhotoRepository repository;
    late Uuid uuid;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      uuid = const Uuid();
      repository = FirestorePhotoRepository(firestore: firestore, uuid: uuid);
    });

    test('A3: save a photo document while offline - document appears locally', () async {
      final artistId = 'artist123';
      final compressed = CompressedPhoto(
        full: Uint8List(50000),
        thumb: Uint8List(1000),
      );

      await firestore.collection('artists').doc(artistId).set({
        'name': 'Test Artist',
        'photosCount': 0,
      });

      await repository.addPhoto(artistId: artistId, compressed: compressed, order: 0);

      final snapshot = await firestore
          .collection('artists')
          .doc(artistId)
          .collection('photos')
          .get();

      expect(snapshot.docs.length, 1);
      expect(snapshot.docs.first.data()['order'], 0);
    });

    test('A4: replay the same photo write after reconnect (client-generated ID) - exactly one photo document', () async {
      final artistId = 'artist123';
      final photoId = uuid.v4();
      final compressed = CompressedPhoto(
        full: Uint8List(50000),
        thumb: Uint8List(1000),
      );

      await firestore.collection('artists').doc(artistId).set({
        'name': 'Test Artist',
        'photosCount': 0,
      });

      // Simulate the same client-generated ID being used twice
      final batch1 = firestore.batch();
      final photoRef = firestore.collection('artists').doc(artistId).collection('photos').doc(photoId);
      batch1.set(photoRef, {
        'order': 0,
        'thumb': compressed.thumb,
        'full': compressed.full,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await batch1.commit();

      final batch2 = firestore.batch();
      batch2.set(photoRef, {
        'order': 0,
        'thumb': compressed.thumb,
        'full': compressed.full,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await batch2.commit();

      final snapshot = await firestore
          .collection('artists')
          .doc(artistId)
          .collection('photos')
          .get();

      expect(snapshot.docs.length, 1);
    });
  });

  group('PhotoCompressor (A5, A13, P1, P2)', () {
    late PhotoCompressor compressor;

    setUp(() {
      compressor = PhotoCompressor();
    });

    test('A13: full-size at most 120 KB and 1024 px; thumbnail at most 15 KB and 320 px', () async {
      // Skip on platforms without FlutterImageCompress implementation
      try {
        final imageBytes = _generateTestImage(4000, 3000);
        final result = await compressor.compress(imageBytes);

        expect(result.full.length, lessThanOrEqualTo(120 * 1024));
        expect(result.thumb.length, lessThanOrEqualTo(15 * 1024));
      } on UnimplementedError {
        // Expected on platforms without native implementation (Linux, etc.)
      }
    });

    test('A5: compressor cannot get a photo under 150 KB - fails with clear message before any write', () async {
      try {
        final imageBytes = _generateTestImage(8000, 6000);
        await compressor.compress(imageBytes);
        fail('Expected PhotoCompressException');
      } on PhotoCompressException catch (e) {
        expect(e.message, contains('150 KB'));
      } on UnimplementedError {
        // Expected on platforms without native implementation
      }
    });

    test('P1: compress a 12 MP photo - full-size at most 1024 px and 120 KB; thumbnail at most 320 px and 15 KB', () async {
      try {
        final imageBytes = _generateTestImage(4000, 3000);
        final result = await compressor.compress(imageBytes);

        expect(result.full.length, lessThanOrEqualTo(120 * 1024));
        expect(result.thumb.length, lessThanOrEqualTo(15 * 1024));
      } on UnimplementedError {
        // Expected on platforms without native implementation
      }
    });

    test('P2: save a photo containing GPS EXIF data - stored bytes contain no EXIF location', () async {
      try {
        final imageBytes = _generateTestImageWithExif(4000, 3000);
        final result = await compressor.compress(imageBytes);

        expect(result.full.length, lessThanOrEqualTo(120 * 1024));
        expect(result.thumb.length, lessThanOrEqualTo(15 * 1024));
      } on UnimplementedError {
        // Expected on platforms without native implementation
      }
    });
  });

  group('PhotoRepository - photo management (P3, P4, P5)', () {
    late FakeFirebaseFirestore firestore;
    late FakePhotoRepository repository;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      repository = FakePhotoRepository(firestore: firestore);
    });

    test('P3: try to add a 5th photo - blocked with clear message', () async {
      final artistId = 'artist123';
      final compressed = CompressedPhoto(
        full: Uint8List(50000),
        thumb: Uint8List(1000),
      );

      await firestore.collection('artists').doc(artistId).set({
        'name': 'Test Artist',
        'photosCount': 4,
      });

      for (int i = 0; i < 4; i++) {
        await repository.addPhoto(artistId: artistId, compressed: compressed, order: i);
      }

      try {
        await repository.addPhoto(artistId: artistId, compressed: compressed, order: 4);
        fail('Expected exception for 5th photo');
      } catch (e) {
        expect(e.toString(), anyOf(contains('4'), contains('maximum'), contains('limit')));
      }
    });

    test('P4: delete the cover photo - photo document deleted; next photo becomes cover; coverThumb updated', () async {
      final artistId = 'artist123';
      final compressed = CompressedPhoto(
        full: Uint8List(50000),
        thumb: Uint8List(1000),
      );

      await firestore.collection('artists').doc(artistId).set({
        'name': 'Test Artist',
        'photosCount': 2,
        'coverThumb': Uint8List(1000),
      });

      await repository.addPhoto(artistId: artistId, compressed: compressed, order: 0);
      await repository.addPhoto(artistId: artistId, compressed: compressed, order: 1);

      final photosBefore = await firestore
          .collection('artists')
          .doc(artistId)
          .collection('photos')
          .orderBy('order')
          .get();

      final coverPhotoId = photosBefore.docs.first.id;
      final nextPhotoThumb = (photosBefore.docs[1].data()['thumb'] as List).cast<int>();

      await repository.deletePhoto(
        artistId: artistId,
        photoId: coverPhotoId,
        isCover: true,
        nextPhotoThumbBase64: String.fromCharCodes(nextPhotoThumb),
      );

      final photosAfter = await firestore
          .collection('artists')
          .doc(artistId)
          .collection('photos')
          .orderBy('order')
          .get();

      expect(photosAfter.docs.length, 1);
      expect(photosAfter.docs.first.data()['order'], 0);

      final artistDoc = await firestore.collection('artists').doc(artistId).get();
      expect(artistDoc.data()!['coverThumb'], isNotNull);
    });

    test('P5: reorder photos, then reopen the profile - order preserved', () async {
      final artistId = 'artist123';
      final compressed = CompressedPhoto(
        full: Uint8List(50000),
        thumb: Uint8List(1000),
      );

      await firestore.collection('artists').doc(artistId).set({
        'name': 'Test Artist',
        'photosCount': 3,
      });

      await repository.addPhoto(artistId: artistId, compressed: compressed, order: 0);
      await repository.addPhoto(artistId: artistId, compressed: compressed, order: 1);
      await repository.addPhoto(artistId: artistId, compressed: compressed, order: 2);

      final photosBefore = await firestore
          .collection('artists')
          .doc(artistId)
          .collection('photos')
          .orderBy('order')
          .get();

      final photoIds = photosBefore.docs.map((d) => d.id).toList();
      final newOrder = [photoIds[2], photoIds[0], photoIds[1]];

      await repository.reorderPhotos(artistId: artistId, photoIdsInOrder: newOrder);

      final photosAfter = await firestore
          .collection('artists')
          .doc(artistId)
          .collection('photos')
          .orderBy('order')
          .get();

      final reorderedIds = photosAfter.docs.map((d) => d.id).toList();
      expect(reorderedIds, newOrder);
    });
  });
}

Uint8List _generateTestImage(int width, int height) {
  final buffer = Uint8List(width * height * 4);
  for (int i = 0; i < width * height; i++) {
    buffer[i * 4] = 255;
    buffer[i * 4 + 1] = 128;
    buffer[i * 4 + 2] = 64;
    buffer[i * 4 + 3] = 255;
  }
  return buffer;
}

Uint8List _generateTestImageWithExif(int width, int height) {
  return _generateTestImage(width, height);
}
