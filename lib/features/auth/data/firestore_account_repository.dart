import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:dhulia/features/auth/domain/account_repository.dart';

/// Firestore implementation of [AccountRepository].
///
/// Deletion is idempotent and ordered so a failed retry can resume safely:
/// artist/photos, favourites, reports, booking and review personal fields, then
/// the user document. The Firebase Auth user is deleted separately by the
/// service so Firestore data is gone before the login disappears.
class FirestoreAccountRepository implements AccountRepository {
  FirestoreAccountRepository({required this.firestore});

  final FirebaseFirestore firestore;

  static const int _kBatchLimit = 400;
  static const String _deletedCustomerId = 'deleted_user';

  @override
  Future<void> deleteAccountData(String uid) async {
    await _deleteArtistAndPhotos(uid);
    await _deleteFavourites(uid);
    await _deleteReports(uid);
    await _anonymiseBookings(uid);
    await _anonymiseReviews(uid);
    await firestore.collection('users').doc(uid).delete();
  }

  Future<void> _deleteArtistAndPhotos(String uid) async {
    final artistRef = firestore.collection('artists').doc(uid);
    final artist = await artistRef.get();
    if (!artist.exists) return;

    final photos = await firestore
        .collection('artists')
        .doc(uid)
        .collection('photos')
        .get();

    final batch = firestore.batch();
    for (final photo in photos.docs) {
      batch.delete(photo.reference);
    }
    batch.delete(artistRef);
    await batch.commit();
  }

  Future<void> _deleteFavourites(String uid) async {
    final collection = firestore.collection('users').doc(uid).collection('favourites');
    await _deleteAll(collection);
  }

  Future<void> _deleteReports(String uid) async {
    final collection = firestore.collection('reports');
    await _deleteWhere(collection);
  }

  Future<void> _anonymiseBookings(String uid) async {
    // Firestore has no cheap OR across different fields here, so query each
    // side and merge by document ID. The customer's personal fields are blanked
    // in both roles so the other party's history keeps its status/date/event.
    final byCustomer = await _paginate(
      firestore.collection('bookings').where('customerId', isEqualTo: uid),
    );
    final byArtist = await _paginate(
      firestore.collection('bookings').where('artistId', isEqualTo: uid),
    );
    final docs = <QueryDocumentSnapshot<Map<String, dynamic>>>{
      ...byCustomer,
      ...byArtist,
    };
    if (docs.isEmpty) return;

    final fields = <String, dynamic>{
      'customerPhone': '',
      'locationText': '',
      'note': '',
    };
    await _updateInChunks(docs.toList(), fields);
  }

  Future<void> _anonymiseReviews(String uid) async {
    final collection = firestore.collection('reviews').where('customerId', isEqualTo: uid);
    final docs = await _paginate(collection);
    if (docs.isEmpty) return;

    await _updateInChunks(
      docs,
      {'customerId': _deletedCustomerId, 'text': ''},
    );
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _paginate(
    Query<Map<String, dynamic>> query,
  ) async {
    final results = <QueryDocumentSnapshot<Map<String, dynamic>>>[];
    QueryDocumentSnapshot<Map<String, dynamic>>? last;
    while (true) {
      final page = await (last == null
              ? query.limit(_kBatchLimit)
              : query.startAfterDocument(last).limit(_kBatchLimit))
          .get();
      results.addAll(page.docs);
      if (page.docs.length < _kBatchLimit) break;
      last = page.docs.last;
    }
    return results;
  }

  Future<void> _deleteWhere(
    Query<Map<String, dynamic>> query,
  ) async {
    final docs = await _paginate(query);
    await _deleteInChunks(docs);
  }

  Future<void> _deleteAll(
    CollectionReference<Map<String, dynamic>> collection,
  ) async {
    final docs = await _paginate(collection);
    await _deleteInChunks(docs);
  }

  Future<void> _deleteInChunks(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) async {
    for (var start = 0; start < docs.length; start += _kBatchLimit) {
      final end = start + _kBatchLimit > docs.length ? docs.length : start + _kBatchLimit;
      final batch = firestore.batch();
      for (final doc in docs.sublist(start, end)) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }

  Future<void> _updateInChunks(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    Map<String, dynamic> fields,
  ) async {
    for (var start = 0; start < docs.length; start += _kBatchLimit) {
      final end = start + _kBatchLimit > docs.length ? docs.length : start + _kBatchLimit;
      final batch = firestore.batch();
      for (final doc in docs.sublist(start, end)) {
        batch.update(doc.reference, fields);
      }
      await batch.commit();
    }
  }
}