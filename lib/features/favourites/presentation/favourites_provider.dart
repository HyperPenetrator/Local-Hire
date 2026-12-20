import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dhulia/features/auth/presentation/auth_controller.dart';
import 'package:dhulia/main.dart' as app_main;

/// Watches the list of artist IDs favourited by the current user.
final favouriteArtistIdsProvider = StreamProvider<List<String>>((ref) {
  final uid = ref.watch(authControllerProvider).user?.uid;
  if (uid == null) return Stream<List<String>>.value(const <String>[]);
  return ref.watch(app_main.favouriteRepositoryProvider)
      .watchFavouriteArtistIds(uid);
});

/// Toggles [artistId] for the current user. Returns whether it is now favourited.
/// The write is Firestore-queued, so it succeeds offline and the stream updates
/// optimistically through local cache.
Future<bool> toggleFavourite(
  WidgetRef ref,
  String artistId,
) async {
  final uid = ref.read(authControllerProvider).user?.uid;
  if (uid == null) return false;
  final repository = ref.read(app_main.favouriteRepositoryProvider);
  final currentlyFavourited = await repository.isFavourite(uid, artistId);
  await repository.toggleFavourite(uid, artistId);
  return !currentlyFavourited;
}
