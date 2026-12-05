import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dhulia/core/utils/id_generator.dart';
import 'package:dhulia/core/utils/write_optimistic.dart';
import 'package:dhulia/features/artists/domain/artist_filter.dart';
import 'package:dhulia/features/artists/domain/artist_model.dart';
import 'package:dhulia/features/artists/domain/artist_repository.dart';

class FirestoreArtistRepository implements ArtistRepository {
  static const int _kPageSize = 20;

  FirestoreArtistRepository({
    required FirebaseFirestore firestore,
    IdGenerator? idGenerator,
  }) : _firestore = firestore,
       _idGenerator = idGenerator ?? const IdGenerator();

  final FirebaseFirestore _firestore;
  final IdGenerator _idGenerator;

  DocumentReference<Map<String, dynamic>> _artistRef(String artistId) {
    return _firestore.collection('artists').doc(artistId);
  }

  @override
  Stream<Artist?> watchArtist(String artistId) {
    return _artistRef(artistId).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;
      return Artist.fromMap(snapshot.id, snapshot.data()!);
    });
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
    // Query note (docs/02-features-screens.md 5.3): Firestore allows only one
    // `array-contains` per query, so district is the only filter pushed to the
    // server. Category, group size and budget are applied in memory on each
    // page below. Name search uses a prefix match on `nameLower` and replaces
    // the district query. Hidden artists are excluded on the server and again
    // in memory (defense in depth).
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

    final snapshot = await query.get(options ?? const GetOptions(source: Source.server));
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
    final protectedFields = {'verified', 'hidden', 'ratingSum', 'ratingCount', 'nameLower'};
    final filteredData = Map<String, dynamic>.from(data);
    for (final field in protectedFields) {
      filteredData.remove(field);
    }

    // If name is being updated, also update nameLower
    if (filteredData.containsKey('name')) {
      filteredData['nameLower'] = (filteredData['name'] as String).toLowerCase();
    }

    await _artistRef(artistId).update(filteredData);
  }

  @override
  Future<void> addUnavailableDate({
    required String artistId,
    required String date,
  }) async {
    await _artistRef(artistId).update({
      'unavailableDates': FieldValue.arrayUnion([date]),
    });
  }

  @override
  Future<void> removeUnavailableDate({
    required String artistId,
    required String date,
  }) async {
    await _artistRef(artistId).update({
      'unavailableDates': FieldValue.arrayRemove([date]),
    });
  }

  /// Optimistic update that returns a result with sync state tracking
  OptimisticWriteResult<Artist> updateArtistOptimistic({
    required String artistId,
    required Map<String, dynamic> data,
    required Artist Function() createLocalModel,
  }) {
    // Filter out protected fields that users cannot change
    final protectedFields = {'verified', 'hidden', 'ratingSum', 'ratingCount', 'nameLower'};
    final filteredData = Map<String, dynamic>.from(data);
    for (final field in protectedFields) {
      filteredData.remove(field);
    }

    // If name is being updated, also update nameLower
    if (filteredData.containsKey('name')) {
      filteredData['nameLower'] = (filteredData['name'] as String).toLowerCase();
    }

    return writeOptimisticUpdate<Artist>(
      firestore: _firestore,
      collection: 'artists',
      id: artistId,
      data: filteredData,
      createLocalModel: createLocalModel,
    );
  }
}
