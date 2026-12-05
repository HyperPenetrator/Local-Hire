import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';

import 'package:dhulia/core/utils/id_generator.dart';
import 'package:dhulia/features/artists/data/artist_repository_impl.dart';
import 'package:dhulia/features/artists/data/fake_artist_repository.dart';
import 'package:dhulia/features/artists/domain/artist_model.dart';
import 'package:dhulia/features/artists/domain/artist_repository.dart';

void main() {
  group('ArtistRepository offline behaviour', () {
    late FakeFirebaseFirestore firestore;
    late ArtistRepository repository;
    late Uuid uuid;
    late IdGenerator idGenerator;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      uuid = const Uuid();
      idGenerator = IdGenerator(uuid: uuid);
      repository = FirestoreArtistRepository(firestore: firestore, idGenerator: idGenerator);
    });

    test('createArtist creates document with all fields', () async {
      final artistId = 'artist123';
      final artist = Artist(
        id: artistId,
        name: 'Test Artist',
        nameLower: 'test artist',
        categories: ['bihu'],
        groupSize: 'solo',
        districts: ['kamrup'],
        priceFrom: 5000,
        priceNote: 'negotiable',
        languages: ['assamese'],
        bio: 'Test bio',
        coverThumb: null,
        videoLinks: [],
        phone: '9876543210',
        whatsapp: '9876543210',
        unavailableDates: [],
        verified: false,
        ratingSum: 0,
        ratingCount: 0,
        hidden: false,
      );

      await repository.createArtist(artistId: artistId, artist: artist);

      final doc = await firestore.collection('artists').doc(artistId).get();
      expect(doc.exists, isTrue);
      expect(doc.data()!['name'], 'Test Artist');
      expect(doc.data()!['nameLower'], 'test artist');
      expect(doc.data()!['categories'], ['bihu']);
      expect(doc.data()!['verified'], false);
      expect(doc.data()!['ratingSum'], 0);
      expect(doc.data()!['ratingCount'], 0);
      expect(doc.data()!['hidden'], false);
    });

    test('watchArtist emits artist data', () async {
      final artistId = 'artist123';
      final artist = Artist(
        id: artistId,
        name: 'Test Artist',
        nameLower: 'test artist',
        categories: ['bihu'],
        groupSize: 'solo',
        districts: ['kamrup'],
        priceFrom: 5000,
        priceNote: 'negotiable',
        languages: ['assamese'],
        bio: 'Test bio',
        coverThumb: null,
        videoLinks: [],
        phone: '9876543210',
        whatsapp: '9876543210',
        unavailableDates: [],
        verified: false,
        ratingSum: 0,
        ratingCount: 0,
        hidden: false,
      );

      await firestore.collection('artists').doc(artistId).set(artist.toMap());

      final stream = repository.watchArtist(artistId);
      final emitted = await stream.first;
      expect(emitted, isNotNull);
      expect(emitted!.name, 'Test Artist');
    });

    test('getArtist returns null for non-existent artist', () async {
      final result = await repository.getArtist('nonexistent');
      expect(result, isNull);
    });

    test('updateArtist updates only changed fields', () async {
      final artistId = 'artist123';
      final artist = Artist(
        id: artistId,
        name: 'Test Artist',
        nameLower: 'test artist',
        categories: ['bihu'],
        groupSize: 'solo',
        districts: ['kamrup'],
        priceFrom: 5000,
        priceNote: 'negotiable',
        languages: ['assamese'],
        bio: 'Test bio',
        coverThumb: null,
        videoLinks: [],
        phone: '9876543210',
        whatsapp: '9876543210',
        unavailableDates: [],
        verified: false,
        ratingSum: 0,
        ratingCount: 0,
        hidden: false,
      );

      await firestore.collection('artists').doc(artistId).set(artist.toMap());

      await repository.updateArtist(
        artistId: artistId,
        data: {'name': 'Updated Artist', 'priceFrom': 6000},
      );

      final doc = await firestore.collection('artists').doc(artistId).get();
      expect(doc.data()!['name'], 'Updated Artist');
      expect(doc.data()!['nameLower'], 'updated artist'); // Should be auto-updated
      expect(doc.data()!['priceFrom'], 6000);
      // Other fields should remain unchanged
      expect(doc.data()!['bio'], 'Test bio');
      expect(doc.data()!['categories'], ['bihu']);
    });

    test('updateArtist does not allow changing protected fields', () async {
      final artistId = 'artist123';
      final artist = Artist(
        id: artistId,
        name: 'Test Artist',
        nameLower: 'test artist',
        categories: ['bihu'],
        groupSize: 'solo',
        districts: ['kamrup'],
        priceFrom: 5000,
        priceNote: 'negotiable',
        languages: ['assamese'],
        bio: 'Test bio',
        coverThumb: null,
        videoLinks: [],
        phone: '9876543210',
        whatsapp: '9876543210',
        unavailableDates: [],
        verified: false,
        ratingSum: 0,
        ratingCount: 0,
        hidden: false,
      );

      await firestore.collection('artists').doc(artistId).set(artist.toMap());

      // Try to update protected fields - they should be filtered out
      await repository.updateArtist(
        artistId: artistId,
        data: {
          'verified': true,
          'hidden': true,
          'ratingSum': 100,
          'ratingCount': 10,
        },
      );

      final doc = await firestore.collection('artists').doc(artistId).get();
      // Protected fields should remain unchanged
      expect(doc.data()!['verified'], false);
      expect(doc.data()!['hidden'], false);
      expect(doc.data()!['ratingSum'], 0);
      expect(doc.data()!['ratingCount'], 0);
    });

    test('addUnavailableDate adds date to array', () async {
      final artistId = 'artist123';
      final artist = Artist(
        id: artistId,
        name: 'Test Artist',
        nameLower: 'test artist',
        categories: ['bihu'],
        groupSize: 'solo',
        districts: ['kamrup'],
        priceFrom: 5000,
        priceNote: 'negotiable',
        languages: ['assamese'],
        bio: 'Test bio',
        coverThumb: null,
        videoLinks: [],
        phone: '9876543210',
        whatsapp: '9876543210',
        unavailableDates: [],
        verified: false,
        ratingSum: 0,
        ratingCount: 0,
        hidden: false,
      );

      await firestore.collection('artists').doc(artistId).set(artist.toMap());

      await repository.addUnavailableDate(artistId: artistId, date: '2025-12-25');

      final doc = await firestore.collection('artists').doc(artistId).get();
      expect(doc.data()!['unavailableDates'], contains('2025-12-25'));
    });

    test('removeUnavailableDate removes date from array', () async {
      final artistId = 'artist123';
      final artist = Artist(
        id: artistId,
        name: 'Test Artist',
        nameLower: 'test artist',
        categories: ['bihu'],
        groupSize: 'solo',
        districts: ['kamrup'],
        priceFrom: 5000,
        priceNote: 'negotiable',
        languages: ['assamese'],
        bio: 'Test bio',
        coverThumb: null,
        videoLinks: [],
        phone: '9876543210',
        whatsapp: '9876543210',
        unavailableDates: ['2025-12-25', '2025-12-26'],
        verified: false,
        ratingSum: 0,
        ratingCount: 0,
        hidden: false,
      );

      await firestore.collection('artists').doc(artistId).set(artist.toMap());

      await repository.removeUnavailableDate(artistId: artistId, date: '2025-12-25');

      final doc = await firestore.collection('artists').doc(artistId).get();
      expect(doc.data()!['unavailableDates'], isNot(contains('2025-12-25')));
      expect(doc.data()!['unavailableDates'], contains('2025-12-26'));
    });
  });

  group('FakeArtistRepository', () {
    late FakeFirebaseFirestore firestore;
    late FakeArtistRepository repository;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      repository = FakeArtistRepository(firestore: firestore);
    });

    test('createArtist creates document', () async {
      final artistId = 'artist123';
      final artist = Artist(
        id: artistId,
        name: 'Test Artist',
        nameLower: 'test artist',
        categories: ['bihu'],
        groupSize: 'solo',
        districts: ['kamrup'],
        priceFrom: 5000,
        priceNote: 'negotiable',
        languages: ['assamese'],
        bio: 'Test bio',
        coverThumb: null,
        videoLinks: [],
        phone: '9876543210',
        whatsapp: '9876543210',
        unavailableDates: [],
        verified: false,
        ratingSum: 0,
        ratingCount: 0,
        hidden: false,
      );

      await repository.createArtist(artistId: artistId, artist: artist);

      final doc = await firestore.collection('artists').doc(artistId).get();
      expect(doc.exists, isTrue);
      expect(doc.data()!['name'], 'Test Artist');
    });

    test('updateArtist updates fields and auto-updates nameLower', () async {
      final artistId = 'artist123';
      final artist = Artist(
        id: artistId,
        name: 'Test Artist',
        nameLower: 'test artist',
        categories: ['bihu'],
        groupSize: 'solo',
        districts: ['kamrup'],
        priceFrom: 5000,
        priceNote: 'negotiable',
        languages: ['assamese'],
        bio: 'Test bio',
        coverThumb: null,
        videoLinks: [],
        phone: '9876543210',
        whatsapp: '9876543210',
        unavailableDates: [],
        verified: false,
        ratingSum: 0,
        ratingCount: 0,
        hidden: false,
      );

      await firestore.collection('artists').doc(artistId).set(artist.toMap());

      await repository.updateArtist(
        artistId: artistId,
        data: {'name': 'Updated Artist', 'priceFrom': 6000},
      );

      final doc = await firestore.collection('artists').doc(artistId).get();
      expect(doc.data()!['name'], 'Updated Artist');
      expect(doc.data()!['nameLower'], 'updated artist');
      expect(doc.data()!['priceFrom'], 6000);
    });

    test('updateArtist filters protected fields', () async {
      final artistId = 'artist123';
      final artist = Artist(
        id: artistId,
        name: 'Test Artist',
        nameLower: 'test artist',
        categories: ['bihu'],
        groupSize: 'solo',
        districts: ['kamrup'],
        priceFrom: 5000,
        priceNote: 'negotiable',
        languages: ['assamese'],
        bio: 'Test bio',
        coverThumb: null,
        videoLinks: [],
        phone: '9876543210',
        whatsapp: '9876543210',
        unavailableDates: [],
        verified: false,
        ratingSum: 0,
        ratingCount: 0,
        hidden: false,
      );

      await firestore.collection('artists').doc(artistId).set(artist.toMap());

      await repository.updateArtist(
        artistId: artistId,
        data: {
          'verified': true,
          'hidden': true,
          'ratingSum': 100,
          'ratingCount': 10,
        },
      );

      final doc = await firestore.collection('artists').doc(artistId).get();
      expect(doc.data()!['verified'], false);
      expect(doc.data()!['hidden'], false);
      expect(doc.data()!['ratingSum'], 0);
      expect(doc.data()!['ratingCount'], 0);
    });

    test('addUnavailableDate uses arrayUnion', () async {
      final artistId = 'artist123';
      final artist = Artist(
        id: artistId,
        name: 'Test Artist',
        nameLower: 'test artist',
        categories: ['bihu'],
        groupSize: 'solo',
        districts: ['kamrup'],
        priceFrom: 5000,
        priceNote: 'negotiable',
        languages: ['assamese'],
        bio: 'Test bio',
        coverThumb: null,
        videoLinks: [],
        phone: '9876543210',
        whatsapp: '9876543210',
        unavailableDates: ['2025-12-25'],
        verified: false,
        ratingSum: 0,
        ratingCount: 0,
        hidden: false,
      );

      await firestore.collection('artists').doc(artistId).set(artist.toMap());

      // Add same date again - should not duplicate
      await repository.addUnavailableDate(artistId: artistId, date: '2025-12-25');
      await repository.addUnavailableDate(artistId: artistId, date: '2025-12-26');

      final doc = await firestore.collection('artists').doc(artistId).get();
      final dates = (doc.data()!['unavailableDates'] as List).cast<String>();
      expect(dates.length, 2);
      expect(dates, contains('2025-12-25'));
      expect(dates, contains('2025-12-26'));
    });

    test('removeUnavailableDate uses arrayRemove', () async {
      final artistId = 'artist123';
      final artist = Artist(
        id: artistId,
        name: 'Test Artist',
        nameLower: 'test artist',
        categories: ['bihu'],
        groupSize: 'solo',
        districts: ['kamrup'],
        priceFrom: 5000,
        priceNote: 'negotiable',
        languages: ['assamese'],
        bio: 'Test bio',
        coverThumb: null,
        videoLinks: [],
        phone: '9876543210',
        whatsapp: '9876543210',
        unavailableDates: ['2025-12-25', '2025-12-26'],
        verified: false,
        ratingSum: 0,
        ratingCount: 0,
        hidden: false,
      );

      await firestore.collection('artists').doc(artistId).set(artist.toMap());

      await repository.removeUnavailableDate(artistId: artistId, date: '2025-12-25');

      final doc = await firestore.collection('artists').doc(artistId).get();
      final dates = (doc.data()!['unavailableDates'] as List).cast<String>();
      expect(dates.length, 1);
      expect(dates, contains('2025-12-26'));
    });

    test('seedArtist creates document for testing', () async {
      final artistId = 'artist123';
      final artist = Artist(
        id: artistId,
        name: 'Test Artist',
        nameLower: 'test artist',
        categories: ['bihu'],
        groupSize: 'solo',
        districts: ['kamrup'],
        priceFrom: 5000,
        priceNote: 'negotiable',
        languages: ['assamese'],
        bio: 'Test bio',
        coverThumb: null,
        videoLinks: [],
        phone: '9876543210',
        whatsapp: '9876543210',
        unavailableDates: [],
        verified: false,
        ratingSum: 0,
        ratingCount: 0,
        hidden: false,
      );

      await repository.seedArtist(artist);

      final doc = await firestore.collection('artists').doc(artistId).get();
      expect(doc.exists, isTrue);
      expect(doc.data()!['name'], 'Test Artist');
    });
  });
}
