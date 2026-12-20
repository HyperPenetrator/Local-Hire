abstract class FavouriteRepository {
  /// Stream of favourited artist IDs for the given user.
  Stream<List<String>> watchFavouriteArtistIds(String uid);

  /// Favourited artist IDs for the given user (one-time read).
  Future<List<String>> getFavouriteArtistIds(String uid);

  /// Whether [artistId] is favourited by [uid].
  Future<bool> isFavourite(String uid, String artistId);

  /// Toggle favourite state for [artistId] by [uid].
  ///
  /// Performed optimistically: the UI reflects the new state immediately and
  /// the Firestore write completes in the background (offline-safe).
  Future<void> toggleFavourite(String uid, String artistId);
}
