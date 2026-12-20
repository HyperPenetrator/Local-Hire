import 'package:flutter/material.dart';

import 'package:dhulia/core/utils/formatters.dart';
import 'package:dhulia/features/artists/domain/artist_model.dart';
import 'package:dhulia/features/favourites/presentation/favourite_heart.dart';
import 'package:dhulia/l10n/app_localizations.dart';

class ArtistCard extends StatelessWidget {
  const ArtistCard({
    super.key,
    required this.artist,
    this.onTap,
    this.isFavourite,
    this.onToggleFavourite,
  });

  final Artist artist;
  final VoidCallback? onTap;
  final bool? isFavourite;
  final VoidCallback? onToggleFavourite;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final hasPhoto = artist.coverThumb != null && artist.coverThumb!.isNotEmpty;
    final rating = artist.ratingCount > 0
        ? l10n.ratingFormat(
            artist.ratingCount.toString(),
            artist.averageRating.toStringAsFixed(1),
          )
        : null;

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: hasPhoto
                      ? Image.memory(
                          artist.coverThumb!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        )
                      : Container(
                          color: theme.colorScheme.surfaceContainerHighest,
                          alignment: Alignment.center,
                          child: Icon(
                            _categoryIcon(
                              artist.categories.isNotEmpty
                                  ? artist.categories.first
                                  : null,
                            ),
                            size: 32,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                ),
                if (isFavourite != null && onToggleFavourite != null)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: FavouriteHeart(
                      isFavourited: isFavourite ?? false,
                      onTap: onToggleFavourite,
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      artist.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  if (artist.verified)
                    Chip(
                      label: Text(
                        l10n.verifiedBadge,
                        style: const TextStyle(fontSize: 11),
                      ),
                      avatar: const Icon(Icons.verified, size: 16),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
              child: Text(
                '${categoryLabel(artist.categories.isNotEmpty ? artist.categories.first : null, l10n)}'
                '${artist.districts.isNotEmpty ? ' • ${artist.districts.map((d) => formatDistrict(d)).join(", ")}' : ''}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
              child: Text(
                l10n.priceStarting(artist.priceFrom.toString()),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (rating != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                child: Text(rating, style: const TextStyle(fontSize: 13)),
              ),
          ],
        ),
      ),
    );
  }

  static IconData _categoryIcon(String? category) {
    switch (category) {
      case 'categoryBihuDancer':
      case 'categoryBihuTroupe':
        return Icons.people;
      case 'categoryDhol':
      case 'categoryPepaPlayer':
      case 'categoryGogona':
      case 'categoryToka':
      case 'categoryBand':
        return Icons.music_note;
      default:
        return Icons.person;
    }
  }
}
