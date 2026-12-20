import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:dhulia/core/widgets.dart';
import 'package:dhulia/features/artists/presentation/artist_card.dart';
import 'package:dhulia/features/artists/presentation/artist_profile_editor_screen.dart';
import 'package:dhulia/features/favourites/presentation/favourites_provider.dart';
import 'package:dhulia/l10n/app_localizations.dart';

/// Customer Favourites screen: lists artists the user has hearted.
///
/// Reads favourites through [favouriteArtistIdsProvider] (a Firestore stream,
/// so offline works) and renders each artist with a heart toggle. Writes go
/// through [toggleFavourite] and are queued by Firestore (3.1.1 Favourites row).
class FavouritesScreen extends ConsumerWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final favouriteIdsAsync = ref.watch(favouriteArtistIdsProvider);

    return Scaffold(
      backgroundColor: AppColors.bone,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          l10n.favouritesTitle,
          style: TextStyle(
            fontFamily: AppFonts.heading,
            fontSize: AppTextSizes.wordmark,
            color: AppColors.red,
          ),
        ),
      ),
      body: OfflineBanner(
        child: Column(
          children: [
            const GamosaBand(),
            Expanded(
              child: favouriteIdsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => _FavouritesError(),
                data: (ids) {
                  if (ids.isEmpty) return _FavouritesEmpty(l10n);
                  return _FavouritesList(
                    ids: ids,
                    onToggleFavourite: (artistId) =>
                        toggleFavourite(ref, artistId),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(
        variant: BottomNavVariant.customer,
        currentIndex: 1,
      ),
    );
  }
}

class _FavouritesList extends ConsumerWidget {
  const _FavouritesList({
    required this.ids,
    required this.onToggleFavourite,
  });

  final List<String> ids;
  final ValueChanged<String> onToggleFavourite;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenSide,
        8,
        AppSpacing.screenSide,
        16,
      ),
      itemCount: ids.length,
      itemBuilder: (context, index) {
        final artistId = ids[index];
        return Consumer(
          builder: (context, ref, _) {
            final artistAsync = ref.watch(artistProfileProvider(artistId));
            return artistAsync.when(
              loading: () => _SkeletonCard(theme),
              error: (_, _) => _CardError(l10n, artistId),
              data: (artist) {
                if (artist == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.cardGap),
                  child: ArtistCard(
                    artist: artist,
                    isFavourite: true,
                    onTap: () => GoRouter.of(context).go('/artist/$artistId'),
                    onToggleFavourite: () => onToggleFavourite(artistId),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard(this.theme);
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 160,
                  height: 16,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: AppRadii.tag,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 100,
                  height: 12,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: AppRadii.tag,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CardError extends StatelessWidget {
  const _CardError(this.l10n, this.artistId);
  final AppLocalizations l10n;
  final String artistId;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.error_outline),
        title: Text(l10n.errorUnknown),
        subtitle: Text(artistId),
      ),
    );
  }
}

class _FavouritesEmpty extends StatelessWidget {
  const _FavouritesEmpty(this.l10n);
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.screenSide),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite_border, size: 64, color: AppColors.muted),
            const SizedBox(height: 16),
            Text(
              l10n.favouritesEmpty,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppFonts.heading,
                fontSize: AppTextSizes.headlineSm,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.favouritesEmptySubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppFonts.body,
                fontSize: AppTextSizes.body,
                color: AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavouritesError extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        AppLocalizations.of(context).errorUnknown,
        textAlign: TextAlign.center,
      ),
    );
  }
}

/// Used by other screens that embed a single favourited artist card's heart
/// and need to read the current state from the repository (non-Riverpod path).
// (Removed stray fallback; state flows through favouriteArtistIdsProvider.)
