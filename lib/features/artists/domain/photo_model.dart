import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

class Photo {
  const Photo({
    required this.id,
    required this.artistId,
    required this.order,
    required this.thumb,
    required this.full,
    required this.createdAt,
  });

  final String id;
  final String artistId;
  final int order;
  final Uint8List thumb;
  final Uint8List full;
  final Timestamp createdAt;

  factory Photo.fromMap(String id, String artistId, Map<String, dynamic> map) {
    return Photo(
      id: id,
      artistId: artistId,
      order: (map['order'] as num).toInt(),
      thumb: (map['thumb'] as List).cast<int>().toUint8List(),
      full: (map['full'] as List).cast<int>().toUint8List(),
      createdAt: map['createdAt'] as Timestamp,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'order': order,
      'thumb': thumb,
      'full': full,
      'createdAt': createdAt,
    };
  }

  Photo copyWith({
    int? order,
    Uint8List? thumb,
    Uint8List? full,
  }) {
    return Photo(
      id: id,
      artistId: artistId,
      order: order ?? this.order,
      thumb: thumb ?? this.thumb,
      full: full ?? this.full,
      createdAt: createdAt,
    );
  }
}

class CompressedPhoto {
  const CompressedPhoto({
    required this.full,
    required this.thumb,
  });

  final Uint8List full;
  final Uint8List thumb;
}

extension Uint8ListExtension on List<int> {
  Uint8List toUint8List() => Uint8List.fromList(this);
}
