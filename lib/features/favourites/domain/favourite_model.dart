import 'package:cloud_firestore/cloud_firestore.dart';

/// A favourited artist reference stored under `users/{uid}/favourites/{artistId}`.
class Favourite {
  const Favourite({
    required this.uid,
    required this.artistId,
    required this.addedAt,
  });

  final String uid;
  final String artistId;
  final DateTime addedAt;

  factory Favourite.fromMap(String documentId, Map<String, dynamic> map) {
    return Favourite(
      uid: documentId.split('/').first,
      artistId: map['artistId'] as String? ?? documentId,
      addedAt: _parseAddedAt(map['addedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'artistId': artistId,
      'addedAt': addedAt,
    };
  }
}

DateTime _parseAddedAt(dynamic value) {
  if (value == null) return DateTime.now();
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return DateTime.now();
}
