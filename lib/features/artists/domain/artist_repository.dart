import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:dhulia/features/artists/domain/artist_model.dart';

/// One page of artists returned by [ArtistRepository.getArtistsPage].
class ArtistPage {
  const ArtistPage({
    required this.artists,
    required this.lastCursor,
    required this.hasMore,
  });

  /// Artists for this page, after in-memory filtering.
  final List<Artist> artists;

  /// Opaque cursor for the next page (a document id, or a `nameLower` value
  /// when searching by name).
  final String? lastCursor;

  /// Whether the server has more documents beyond this page.
  final bool hasMore;
}

abstract class ArtistRepository {
  Stream<Artist?> watchArtist(String artistId);

  Future<Artist?> getArtist(String artistId);

  /// Reads one page of up to 20 artists (one-time `get`, never a listener).
  ///
  /// District is queried on the server via `array-contains`; `namePrefix`
  /// replaces that query when searching by name. Category, group size and
  /// budget are applied in memory on the returned page.
  ///
  /// [options] lets callers read from the Firestore cache first
  /// (`GetOptions(source: Source.cache)`).
  Future<ArtistPage> getArtistsPage({
    required String? district,
    required String? namePrefix,
    required List<String> categories,
    required String? groupSize,
    required int? priceMax,
    String? startAfterCursor,
    GetOptions? options,
  });

  Future<void> createArtist({
    required String artistId,
    required Artist artist,
  });

  Future<void> updateArtist({
    required String artistId,
    required Map<String, dynamic> data,
  });

  Future<void> addUnavailableDate({
    required String artistId,
    required String date,
  });

  Future<void> removeUnavailableDate({
    required String artistId,
    required String date,
  });
}
