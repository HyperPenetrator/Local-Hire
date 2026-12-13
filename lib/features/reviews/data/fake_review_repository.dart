import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

import '../domain/review_model.dart';
import '../domain/review_repository.dart';

class FakeReviewRepository implements ReviewRepository {
  FakeReviewRepository({FakeFirebaseFirestore? firestore})
      : _firestore = firestore ?? FakeFirebaseFirestore();

  final FakeFirebaseFirestore _firestore;

  @override
  Future<void> submitReview({
    required String reviewId,
    required String bookingId,
    required String artistId,
    required String customerId,
    required int rating,
    required String text,
  }) async {
    final reviewRef = _firestore.collection('reviews').doc(reviewId);
    final artistRef = _firestore.collection('artists').doc(artistId);

    final artistSnap = await artistRef.get();
    if (!artistSnap.exists) {
      await artistRef.set({
        'name': 'Artist',
        'nameLower': 'artist',
        'categories': const ['categoriesBihuTroupe'],
        'groupSize': 'groupSizeSolo',
        'districts': const ['districtsKamrupMetropolitan'],
        'priceFrom': 1000,
        'priceNote': '',
        'languages': const ['languagesAssamese'],
        'bio': '',
        'coverThumb': null,
        'videoLinks': const [],
        'phone': '',
        'whatsapp': '',
        'unavailableDates': const [],
        'verified': false,
        'ratingSum': 0,
        'ratingCount': 0,
        'hidden': false,
      });
    }

    final batch = _firestore.batch();
    batch.set(reviewRef, {
      'bookingId': bookingId,
      'artistId': artistId,
      'customerId': customerId,
      'rating': rating,
      'text': text,
      'createdAt': Timestamp.now(),
    });
    batch.update(artistRef, {
      'ratingSum': FieldValue.increment(rating),
      'ratingCount': FieldValue.increment(1),
    });
    await batch.commit();
  }

  @override
  Future<List<Review>> getReviewsForArtist({
    required String artistId,
    int limit = 10,
    String? startAfterReviewId,
  }) async {
    final snap = await _firestore
        .collection('reviews')
        .where('artistId', isEqualTo: artistId)
        .get();
    return snap.docs.map((d) => Review.fromMap(d.id, d.data())).toList();
  }
}
