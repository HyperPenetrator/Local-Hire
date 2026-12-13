import 'package:cloud_firestore/cloud_firestore.dart';

class Review {
  const Review({
    required this.reviewId,
    required this.bookingId,
    required this.artistId,
    required this.customerId,
    required this.rating,
    required this.text,
    required this.createdAt,
  });

  final String reviewId;
  final String bookingId;
  final String artistId;
  final String customerId;
  final int rating;
  final String text;
  final Timestamp createdAt;

  Map<String, dynamic> toMap() => {
        'bookingId': bookingId,
        'artistId': artistId,
        'customerId': customerId,
        'rating': rating,
        'text': text,
        'createdAt': createdAt,
      };

  static Review fromMap(String id, Map<String, dynamic> data) => Review(
        reviewId: id,
        bookingId: data['bookingId'] as String,
        artistId: data['artistId'] as String,
        customerId: data['customerId'] as String,
        rating: (data['rating'] as num).toInt(),
        text: data['text'] as String? ?? '',
        createdAt: data['createdAt'] as Timestamp,
      );

  double? averageFor(int sum, int count) => count == 0 ? null : sum / count;
}
