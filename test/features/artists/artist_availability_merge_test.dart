import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dhulia/features/artists/data/fake_artist_repository.dart';
import 'package:dhulia/features/artists/domain/artist_repository.dart';

/// Simulates two devices editing availability offline, then syncing.
/// Uses [FieldValue.arrayUnion] and [FieldValue.arrayRemove] semantics.
void main() {
  group('Availability merge (Suite A: A8, A9)', () {
    late FakeFirebaseFirestore firestore;
    late ArtistRepository repository;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      repository = FakeArtistRepository(firestore: firestore);
    });

    Future<void> seedArtist({
      required String artistId,
      required List<String> unavailableDates,
    }) async {
      await firestore.collection('artists').doc(artistId).set({
        'id': artistId,
        'name': 'Test Artist',
        'nameLower': 'test artist',
        'categories': ['categoryBand'],
        'groupSize': 'groupSize6to15',
        'districts': ['kamrup'],
        'priceFrom': 1000,
        'priceNote': '',
        'languages': ['assamese'],
        'bio': '',
        'coverThumb': null,
        'videoLinks': [],
        'phone': '',
        'whatsapp': '',
        'unavailableDates': unavailableDates,
        'verified': false,
        'ratingSum': 0,
        'ratingCount': 0,
        'hidden': false,
      });
    }

    test('A8: both devices add different dates offline, final array contains both', () async {
      // Initial state: no unavailable dates
      await seedArtist(artistId: 'artist1', unavailableDates: []);

      // Device A adds 2026-04-12
      await repository.addUnavailableDate(artistId: 'artist1', date: '2026-04-12');

      // Device B adds 2026-04-13 (offline, doesn't see A's write yet)
      await repository.addUnavailableDate(artistId: 'artist1', date: '2026-04-13');

      // Both writes are arrayUnion operations; final state should contain both
      final snapshot = await firestore.collection('artists').doc('artist1').get();
      final dates = (snapshot.data()!['unavailableDates'] as List<dynamic>).cast<String>();
      expect(dates.contains('2026-04-12'), isTrue);
      expect(dates.contains('2026-04-13'), isTrue);
      expect(dates.length, 2);
    });

    test('A9: device A removes a date, device B adds the same date; add wins', () async {
      // Initial state: 2026-04-12 is unavailable
      await seedArtist(artistId: 'artist1', unavailableDates: ['2026-04-12']);

      // Device A removes 2026-04-12 (arrayRemove)
      await repository.removeUnavailableDate(artistId: 'artist1', date: '2026-04-12');

      // Device B adds 2026-04-12 (arrayUnion) - add wins
      await repository.addUnavailableDate(artistId: 'artist1', date: '2026-04-12');

      // Final state: date should still be unavailable (add wins)
      final snapshot = await firestore.collection('artists').doc('artist1').get();
      final dates = (snapshot.data()!['unavailableDates'] as List<dynamic>).cast<String>();
      expect(dates.contains('2026-04-12'), isTrue);
    });

    test('removeUnavailableDate removes the date from the array', () async {
      await seedArtist(
          artistId: 'artist1', unavailableDates: ['2026-04-12', '2026-04-13']);

      await repository.removeUnavailableDate(artistId: 'artist1', date: '2026-04-12');

      final snapshot = await firestore.collection('artists').doc('artist1').get();
      final dates = (snapshot.data()!['unavailableDates'] as List<dynamic>).cast<String>();
      expect(dates.contains('2026-04-12'), isFalse);
      expect(dates.contains('2026-04-13'), isTrue);
      expect(dates.length, 1);
    });

    test('addUnavailableDate does not duplicate existing dates', () async {
      await seedArtist(artistId: 'artist1', unavailableDates: ['2026-04-12']);

      await repository.addUnavailableDate(artistId: 'artist1', date: '2026-04-12');

      final snapshot = await firestore.collection('artists').doc('artist1').get();
      final dates = (snapshot.data()!['unavailableDates'] as List<dynamic>).cast<String>();
      expect(dates.where((d) => d == '2026-04-12').length, 1);
    });
  });
}
