import 'review_model.dart';

abstract class ReviewRepository {
  Future<void> submitReview({
    required String reviewId,
    required String bookingId,
    required String artistId,
    required String customerId,
    required int rating,
    required String text,
  });

  Future<List<Review>> getReviewsForArtist({
    required String artistId,
    int limit = 10,
    String? startAfterReviewId,
  });
}
