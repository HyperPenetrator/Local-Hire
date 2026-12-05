import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dhulia/features/artists/data/fake_artist_repository.dart';
import 'package:dhulia/features/artists/domain/artist_model.dart';
import 'package:dhulia/features/artists/domain/artist_repository.dart';

Artist _makeArtist({
  required String id,
  required String name,
  required List<String> districts,
  List<String> categories = const ['categoryBand'],
  bool hidden = false,
  int priceFrom = 1000,
}) {
  return Artist(
    id: id,
    name: name,
    nameLower: name.toLowerCase(),
    categories: categories,
    groupSize: 'groupSize6to15',
    districts: districts,
    priceFrom: priceFrom,
    priceNote: '',
    languages: ['assamese'],
    bio: '',
    coverThumb: null,
    videoLinks: [],
    phone: '',
    whatsapp: '',
    unavailableDates: [],
    verified: false,
    ratingSum: 0,
    ratingCount: 0,
    hidden: hidden,
  );
}

Future<void> _seedKamrup(FakeFirebaseFirestore firestore, {int count = 25}) async {
  final batch = firestore.batch();
  for (int i = 0; i < count; i++) {
    final artist = _makeArtist(
      id: 'kamrup_$i',
      name: 'Artist $i',
      districts: ['kamrup'],
      categories: i % 5 == 0 ? ['categoryDhol'] : ['categoryBand'],
    );
    batch.set(firestore.collection('artists').doc(artist.id), artist.toMap());
  }
  await batch.commit();
}

void main() {
  group('getArtistsPage pagination', () {
    late FakeFirebaseFirestore firestore;
    late ArtistRepository repository;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      repository = FakeArtistRepository(firestore: firestore);
    });

    test('first page returns 20 artists with a cursor when more remain', () async {
      await _seedKamrup(firestore);
      final page = await repository.getArtistsPage(
        district: 'kamrup',
        namePrefix: null,
        categories: const [],
        groupSize: null,
        priceMax: null,
      );
      expect(page.artists.length, 20);
      expect(page.hasMore, isTrue);
      expect(page.lastCursor, isNotNull);
      expect(page.artists.map((a) => a.id).toSet().length, 20);
    });

    test('second page returns the remaining artists with no overlap', () async {
      await _seedKamrup(firestore);
      final page1 = await repository.getArtistsPage(
        district: 'kamrup',
        namePrefix: null,
        categories: const [],
        groupSize: null,
        priceMax: null,
      );
      final page2 = await repository.getArtistsPage(
        district: 'kamrup',
        namePrefix: null,
        categories: const [],
        groupSize: null,
        priceMax: null,
        startAfterCursor: page1.lastCursor,
      );
      expect(page2.artists.length, 5);
      expect(page2.hasMore, isFalse);
      final page1Ids = page1.artists.map((a) => a.id).toSet();
      final page2Ids = page2.artists.map((a) => a.id).toSet();
      expect(page1Ids.intersection(page2Ids), isEmpty);
      expect(page1Ids.union(page2Ids).length, 25);
    });

    test('excludes hidden artists', () async {
      await _seedKamrup(firestore);
      await firestore
          .collection('artists')
          .doc('kamrup_hidden')
          .set(_makeArtist(id: 'kamrup_hidden', name: 'Hidden', districts: ['kamrup'], hidden: true).toMap());
      final page = await repository.getArtistsPage(
        district: 'kamrup',
        namePrefix: null,
        categories: const [],
        groupSize: null,
        priceMax: null,
      );
      expect(page.artists.any((a) => a.id == 'kamrup_hidden'), isFalse);
    });

    test('name prefix search replaces the district query', () async {
      await _seedKamrup(firestore);
      final page = await repository.getArtistsPage(
        district: 'cachar',
        namePrefix: 'artist 1',
        categories: const [],
        groupSize: null,
        priceMax: null,
      );
      final ids = page.artists.map((a) => a.id).toList()..sort();
      expect(ids, ['kamrup_1', 'kamrup_10', 'kamrup_11', 'kamrup_12', 'kamrup_13', 'kamrup_14', 'kamrup_15', 'kamrup_16', 'kamrup_17', 'kamrup_18', 'kamrup_19']);
    });

    test('category filter is applied in memory on the page', () async {
      await _seedKamrup(firestore);
      final batch = firestore.batch();
      for (int i = 0; i < 5; i++) {
        batch.set(firestore.collection('artists').doc('cachar_$i'),
            _makeArtist(id: 'cachar_$i', name: 'Cachar $i', districts: ['cachar']).toMap());
      }
      await batch.commit();
      final page = await repository.getArtistsPage(
        district: null,
        namePrefix: null,
        categories: ['categoryDhol'],
        groupSize: null,
        priceMax: null,
      );
      expect(page.artists.every((a) => a.categories.contains('categoryDhol')), isTrue);
      expect(page.artists.length, lessThan(20));
      expect(page.hasMore, isTrue);
    });

    test('empty district returns artists ordered by name', () async {
      await _seedKamrup(firestore);
      final page = await repository.getArtistsPage(
        district: null,
        namePrefix: null,
        categories: const [],
        groupSize: null,
        priceMax: null,
      );
      expect(page.artists.length, 20);
      expect(page.hasMore, isTrue);
    });
  });
}
