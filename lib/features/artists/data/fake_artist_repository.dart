import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

import '../domain/artist_filter.dart';
import '../domain/artist_model.dart';
import '../domain/artist_repository.dart';

class FakeArtistRepository implements ArtistRepository {
  FakeArtistRepository({FakeFirebaseFirestore? firestore})
      : _firestore = firestore ?? FakeFirebaseFirestore();

  final FakeFirebaseFirestore _firestore;

  static const int _kPageSize = 20;

  DocumentReference<Map<String, dynamic>> _artistRef(String artistId) {
    return _firestore.collection('artists').doc(artistId);
  }

  @override
  Stream<Artist?> watchArtist(String artistId) async* {
    Artist? lastArtist;
    try {
      await for (final snapshot in _artistRef(artistId).snapshots()) {
        if (!snapshot.exists) {
          yield lastArtist;
        } else {
          lastArtist = Artist.fromMap(snapshot.id, snapshot.data()!);
          yield lastArtist;
        }
      }
    } catch (_) {
      yield lastArtist;
    }
  }

  @override
  Future<Artist?> getArtist(String artistId) async {
    final snapshot = await _artistRef(artistId).get();
    if (!snapshot.exists) return null;
    return Artist.fromMap(snapshot.id, snapshot.data()!);
  }

  @override
  Future<ArtistPage> getArtistsPage({
    required String? district,
    required String? namePrefix,
    required List<String> categories,
    required String? groupSize,
    required int? priceMax,
    String? startAfterCursor,
    GetOptions? options,
  }) async {
    // Mirrors FirestoreArtistRepository.getArtistsPage against the fake.
    // District is the only server-side filter (array-contains); category,
    // group size and budget are applied in memory on each page. Name search
    // replaces the district query via a prefix match on nameLower.
    Query<Map<String, dynamic>> query =
        _firestore.collection('artists').where('hidden', isEqualTo: false);

    final useNameSearch = namePrefix != null && namePrefix.isNotEmpty;
    if (useNameSearch) {
      final prefix = namePrefix.trim().toLowerCase();
      query = query
          .where('nameLower', isGreaterThanOrEqualTo: prefix)
          .where('nameLower', isLessThanOrEqualTo: '$prefix\uffff')
          .orderBy('nameLower');
    } else if (district != null && district.isNotEmpty) {
      query = query.where('districts', arrayContains: district).orderBy('name');
    } else {
      query = query.orderBy('name');
    }

    if (startAfterCursor != null && startAfterCursor.isNotEmpty) {
      query = query.startAfter([startAfterCursor]);
    }

    query = query.limit(_kPageSize);

    final snapshot = await query.get();
    final artists = snapshot.docs
        .map((doc) => Artist.fromMap(doc.id, doc.data()))
        .toList();

    final filtered = applyInMemoryFilters(
      artists,
      DiscoveryFilters(
        district: district,
        categories: categories,
        groupSize: groupSize,
        priceMax: priceMax,
        namePrefix: namePrefix,
      ),
    );

    return ArtistPage(
      artists: filtered,
      lastCursor: snapshot.docs.isNotEmpty
          ? (useNameSearch
              ? snapshot.docs.last.data()['nameLower'] as String
              : snapshot.docs.last.data()['name'] as String)
          : null,
      hasMore: snapshot.docs.length == _kPageSize,
    );
  }

  @override
  Future<void> createArtist({
    required String artistId,
    required Artist artist,
  }) async {
    final data = artist.toMap();
    await _artistRef(artistId).set(data);
  }

  @override
  Future<void> updateArtist({
    required String artistId,
    required Map<String, dynamic> data,
  }) async {
    // Filter out protected fields that users cannot change
    final protectedFields = {'verified', 'hidden', 'ratingSum', 'ratingCount'};
    final filteredData = Map<String, dynamic>.from(data);
    for (final field in protectedFields) {
      filteredData.remove(field);
    }

    // If name is being updated, also update nameLower
    if (filteredData.containsKey('name')) {
      filteredData['nameLower'] = (filteredData['name'] as String).toLowerCase();
    }

    final doc = await _artistRef(artistId).get();
    if (doc.exists) {
      await _artistRef(artistId).update(filteredData);
    } else {
      await _artistRef(artistId).set(filteredData);
    }
  }

  @override
  Future<void> addUnavailableDate({
    required String artistId,
    required String date,
  }) async {
    final artistRef = _artistRef(artistId);
    final snapshot = await artistRef.get();
    if (!snapshot.exists) {
      final defaultArtist = Artist(
        id: artistId,
        name: 'Artist',
        nameLower: 'artist',
        categories: const ['categoriesBihuTroupe'],
        groupSize: 'groupSizeSolo',
        districts: const ['districtsKamrupMetropolitan'],
        priceFrom: 1000,
        priceNote: '',
        languages: const ['languagesAssamese'],
        bio: '',
        coverThumb: null,
        videoLinks: const [],
        phone: '',
        whatsapp: '',
        unavailableDates: [date],
        verified: false,
        ratingSum: 0,
        ratingCount: 0,
        hidden: false,
      );
      await createArtist(artistId: artistId, artist: defaultArtist);
      return;
    }

    final currentDates = (snapshot.data()!['unavailableDates'] as List<dynamic>? ?? []).cast<String>();
    if (!currentDates.contains(date)) {
      currentDates.add(date);
      await artistRef.update({'unavailableDates': currentDates});
    }
  }

  @override
  Future<void> removeUnavailableDate({
    required String artistId,
    required String date,
  }) async {
    final artistRef = _artistRef(artistId);
    final snapshot = await artistRef.get();
    if (!snapshot.exists) return;

    final currentDates = (snapshot.data()!['unavailableDates'] as List<dynamic>? ?? []).cast<String>();
    currentDates.remove(date);
    await artistRef.update({'unavailableDates': currentDates});
  }

  /// Helper method to seed artist data for tests
  Future<void> seedArtist(Artist artist) async {
    await _artistRef(artist.id).set(artist.toMap());
  }
}
