import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

import 'package:dhulia/features/favourites/domain/favourite_model.dart';
import 'package:dhulia/features/favourites/domain/favourite_repository.dart';

class FakeFavouriteRepository implements FavouriteRepository {
  FakeFavouriteRepository({FakeFirebaseFirestore? firestore})
      : _firestore = firestore ?? FakeFirebaseFirestore();

  final FakeFirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _favouritesRef(String uid) {
    return _firestore.collection('users').doc(uid).collection('favourites');
  }

  DocumentReference<Map<String, dynamic>> _favouriteDoc(String uid, String artistId) {
    return _favouritesRef(uid).doc(artistId);
  }

  @override
  Stream<List<String>> watchFavouriteArtistIds(String uid) {
    return _favouritesRef(uid).snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => doc.id).toList(),
    );
  }

  @override
  Future<List<String>> getFavouriteArtistIds(String uid) async {
    final snapshot = await _favouritesRef(uid).get();
    return snapshot.docs.map((doc) => doc.id).toList();
  }

  @override
  Future<bool> isFavourite(String uid, String artistId) async {
    final doc = await _favouriteDoc(uid, artistId).get();
    return doc.exists;
  }

  @override
  Future<void> toggleFavourite(String uid, String artistId) async {
    final doc = _favouriteDoc(uid, artistId);
    final exists = (await doc.get()).exists;
    if (exists) {
      await doc.delete();
    } else {
      await doc.set(Favourite(
        uid: uid,
        artistId: artistId,
        addedAt: DateTime.now(),
      ).toMap());
    }
  }

  /// Seed favourites for tests.
  Future<void> seedFavourite(String uid, String artistId) async {
    await _favouriteDoc(uid, artistId).set(Favourite(
      uid: uid,
      artistId: artistId,
      addedAt: DateTime.now(),
    ).toMap());
  }
}
