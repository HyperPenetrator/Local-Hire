import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:dhulia/core/errors/app_error.dart';
import 'package:dhulia/core/theme/app_tokens.dart';
import 'package:dhulia/core/widgets.dart';
import 'package:dhulia/core/utils/formatters.dart';
import 'package:dhulia/features/admin/presentation/admin_providers.dart';
import 'package:dhulia/features/admin/presentation/report_artist_dialog.dart';
import 'package:dhulia/features/auth/presentation/auth_controller.dart';
import 'package:dhulia/features/favourites/presentation/favourites_provider.dart';
import 'package:dhulia/features/favourites/presentation/favourite_heart.dart';
import 'package:dhulia/features/artists/data/static_data.dart';
import 'package:dhulia/features/artists/domain/artist_model.dart';
import 'package:dhulia/features/artists/domain/photo_model.dart';
import 'package:dhulia/features/artists/presentation/artist_profile_editor_screen.dart';
import 'package:dhulia/l10n/app_localizations.dart';

class ArtistDetailScreen extends ConsumerWidget {
  const ArtistDetailScreen({super.key, required this.artistId});

  final String artistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artistAsync = ref.watch(artistProfileProvider(artistId));
    final photosAsync = ref.watch(artistPhotosProvider(artistId));
    final favouriteIds = ref.watch(favouriteArtistIdsProvider);

    return Scaffold(
      backgroundColor: AppColors.bone,
      appBar: artistAsync.when(
        loading: () => AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        error: (_, _) => AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        data: (artist) => artist == null
            ? AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                scrolledUnderElevation: 0,
              )
            : null,
      ),
      body: artistAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) {
          final l10n = AppLocalizations.of(context);
          final appError = error is AppError
              ? error
              : mapFirebaseException(error);
          return _buildErrorState(l10n, appError.localizedMessage(l10n), ref);
        },
        data: (artist) {
          if (artist == null) {
            return _buildErrorState(
              AppLocalizations.of(context),
              AppLocalizations.of(context).errorNotFound,
              ref,
              icon: Icons.people_outline,
            );
          }
          return DetailContent(
            artist: artist,
            photosAsync: photosAsync,
            artistId: artistId,
            isFavourite: favouriteIds.valueOrNull?.contains(artistId) ?? false,
            onToggleFavourite: () => toggleFavourite(ref, artistId),
            onReport: () {
              final uid = ref.read(authControllerProvider).user?.uid;
              if (uid == null) return;
              showReportArtistDialog(
                context,
                artistId: artistId,
                reporterId: uid,
                reportRepository: ref.read(reportRepositoryProvider),
              ).then((submitted) {
                if (submitted == true && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(context).reportSubmitted,
                      ),
                    ),
                  );
                }
              });
            },
          );
        },
      ),
    );
  }

  Widget _buildErrorState(
    AppLocalizations l10n,
    String message,
    WidgetRef ref, {
    IconData? icon,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon ?? Icons.error_outline, size: 48, color: AppColors.muted),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              onPressed: () => ref.invalidate(artistProfileProvider(artistId)),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class DetailContent extends StatelessWidget {
  const DetailContent({
    super.key,
    required this.artist,
    required this.photosAsync,
    required this.artistId,
    this.isFavourite = false,
    this.onToggleFavourite,
    this.onReport,
  });

  final Artist artist;
  final AsyncValue<List<Photo>> photosAsync;
  final String artistId;
  final bool isFavourite;
  final VoidCallback? onToggleFavourite;
  final VoidCallback? onReport;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final gradientIndex = artist.categories.isNotEmpty
        ? artistCategories.indexOf(artist.categories.first) %
            AppGradients.photoPlaceholders.length
        : 0;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            children: [
              PhotoHero(
                artist: artist,
                photosAsync: photosAsync,
                gradientIndex: gradientIndex,
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            artist.name,
                            style: TextStyle(
                              fontFamily: AppFonts.heading,
                              fontSize: AppTextSizes.artistNameDetail,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                              height: AppLineHeights.headlineMd,
                            ),
                          ),
                        ),
                        if (artist.verified) const VerifiedBadge(),
                        if (onReport != null)
                          SmallQuietButton(
                            onPressed: onReport,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.flag_outlined, size: 16),
                                const SizedBox(width: 4),
                                Text(l10n.reportTitle),
                              ],
                            ),
                          ),
                        if (isFavourite || onToggleFavourite != null)
                          FavouriteHeart(
                            isFavourited: isFavourite,
                            onTap: onToggleFavourite,
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (artist.categories.isNotEmpty)
                          Chip(
                            label: Text(
                              categoryLabel(artist.categories.first, l10n),
                            ),
                            backgroundColor: AppColors.sand,
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(
                              borderRadius: AppRadii.tag,
                            ),
                            labelStyle: theme.textTheme.labelMedium!.copyWith(
                              fontSize: AppTextSizes.chip,
                              color: AppColors.muted,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                        if (artist.districts.isNotEmpty)
                          Chip(
                            label: Text(formatDistrict(artist.districts.first)),
                            backgroundColor: AppColors.riverTint,
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(
                              borderRadius: AppRadii.tag,
                            ),
                            labelStyle: theme.textTheme.labelMedium!.copyWith(
                              fontSize: AppTextSizes.chip,
                              color: AppColors.river,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                        if (artist.languages.isNotEmpty)
                          Chip(
                            label: Text(formatLanguage(artist.languages.first)),
                            backgroundColor: AppColors.sand,
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(
                              borderRadius: AppRadii.tag,
                            ),
                            labelStyle: theme.textTheme.labelMedium!.copyWith(
                              fontSize: AppTextSizes.chip,
                              color: AppColors.muted,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    RatingText(
                      rating: artist.averageRating,
                      count: artist.ratingCount,
                    ),
                    const SizedBox(height: 12),
                    PriceText(price: artist.priceFrom),
                    if (artist.priceNote.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          artist.priceNote,
                          style: theme.textTheme.bodySmall!.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    if (artist.languages.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        '${l10n.languagesLabel}: ${artist.languages.map((l) => formatLanguage(l)).join(', ')}',
                        style: theme.textTheme.bodyMedium!.copyWith(
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Text(l10n.aboutLabel, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text(
                      artist.bio.isNotEmpty ? artist.bio : '—',
                      style: theme.textTheme.bodyMedium!.copyWith(
                        fontSize: 14,
                        color: AppColors.ink,
                      ),
                    ),
                    if (artist.videoLinks.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        l10n.videosLabel,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      ...artist.videoLinks.map(
                        (link) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              link,
                              style: const TextStyle(fontSize: 14),
                            ),
                            trailing: const Icon(Icons.open_in_new, size: 18),
                            onTap: () => _launchExternal(context, link),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    UnavailableDatesBox(artist: artist),
                    const SizedBox(height: 16),
                    PriceBox(artist: artist),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: SecondaryButton(
                            onPressed: artist.phone.isNotEmpty
                                ? () => _launchExternal(
                                    context,
                                    'tel:${artist.phone}',
                                  )
                                : null,
                            child: Text(l10n.callButton),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SecondaryButton(
                            onPressed: artist.whatsapp.isNotEmpty
                                ? () => _launchExternal(
                                    context,
                                    'https://wa.me/${artist.whatsapp}',
                                  )
                                : null,
                            child: Text(l10n.whatsappButton),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    PrimaryButton(
                      isFullWidth: true,
                      onPressed: () {
                        GoRouter.of(context).push('/booking/request/$artistId');
                      },
                      child: Text(l10n.sendBookingRequest),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _launchExternal(BuildContext context, String url) async {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.platformDefault);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).errorUnknown)),
      );
    }
  }
}

class PhotoHero extends ConsumerStatefulWidget {
  const PhotoHero({
    super.key,
    required this.artist,
    required this.photosAsync,
    required this.gradientIndex,
  });

  final Artist artist;
  final AsyncValue<List<Photo>> photosAsync;
  final int gradientIndex;

  @override
  PhotoHeroState createState() => PhotoHeroState();
}

class PhotoHeroState extends ConsumerState<PhotoHero> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final photos = widget.photosAsync.valueOrNull ?? [];
    final imageCount = photos.isNotEmpty
        ? photos.length
        : (widget.artist.coverThumb != null ? 1 : 0);

    return SizedBox(
      height: 170,
      child: Stack(
        children: [
          widget.photosAsync.when(
            data: (photos) {
              if (imageCount == 0) {
                return HeroPhotoPlaceholder();
              }
              return PageView.builder(
                itemCount: imageCount,
                onPageChanged: (index) => setState(() => _page = index),
                itemBuilder: (context, index) {
                  if (photos.isEmpty) {
                    return Image.memory(
                      widget.artist.coverThumb!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                    );
                  }
                  final photo = photos[index];
                  return InkWell(
                    onTap: () => _showFullScreen(context, photo.full),
                    child: Image.memory(
                      photo.full,
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
                  );
                },
              );
            },
            loading: () => HeroPhotoPlaceholder(),
            error: (_, _) => HeroPhotoPlaceholder(),
          ),
          Positioned(
            top: 10,
            left: 10,
            child: Material(
              color: AppColors.paper.withValues(alpha: 0.9),
              shape: const CircleBorder(),
              child: InkWell(
                onTap: () => Navigator.pop(context),
                borderRadius: BorderRadius.circular(15),
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(Icons.arrow_back, size: 20),
                ),
              ),
            ),
          ),
          if (imageCount > 0)
            Positioned(
              bottom: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.ink.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(
                  l10n.photoCounter('${_page + 1}', '$imageCount'),
                  style: const TextStyle(color: AppColors.paper, fontSize: 11),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showFullScreen(BuildContext context, Uint8List full) {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        child: Column(
          children: [
            Row(
              children: [
                const Expanded(child: SizedBox()),
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.paper),
                  onPressed: () => Navigator.pop(dialogContext),
                ),
              ],
            ),
            Expanded(
              child: Center(
                child: InteractiveViewer(
                  panEnabled: true,
                  scaleEnabled: true,
                  minScale: 0.5,
                  maxScale: 4,
                  child: Image.memory(full),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class UnavailableDatesBox extends StatelessWidget {
  const UnavailableDatesBox({super.key, required this.artist});

  final Artist artist;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: AppRadii.infoBox,
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.availabilityLabel, style: theme.textTheme.titleSmall),
          const SizedBox(height: 6),
          if (artist.unavailableDates.isNotEmpty)
            _UnavailableCalendar(unavailableDates: artist.unavailableDates)
          else
            Text(
              l10n.availabilityAvailableAllDates,
              style: theme.textTheme.bodyMedium!.copyWith(
                color: AppColors.muted,
              ),
            ),
        ],
      ),
    );
  }
}

class _UnavailableCalendar extends StatelessWidget {
  const _UnavailableCalendar({required this.unavailableDates});

  final List<String> unavailableDates;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = DateTime.now();
    final firstDayOfMonth = DateTime(today.year, today.month, 1);
    final lastDayOfMonth = DateTime(today.year, today.month + 1, 0);
    final firstWeekday = firstDayOfMonth.weekday % 7; // 0 = Sunday
    final daysInMonth = lastDayOfMonth.day;

    final unavailableSet = unavailableDates.toSet();

    return Column(
      children: [
        Row(
          children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
              .map(
                (d) => Expanded(
                  child: Center(
                    child: Text(
                      d,
                      style: theme.textTheme.labelSmall!.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 4),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: 1,
            crossAxisSpacing: 2,
            mainAxisSpacing: 2,
          ),
          itemCount: firstWeekday + daysInMonth,
          itemBuilder: (context, index) {
            if (index < firstWeekday) {
              return const SizedBox.shrink();
            }
            final day = index - firstWeekday + 1;
            final iso =
                '${today.year}-${today.month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
            final isUnavailable = unavailableSet.contains(iso);

            return Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isUnavailable ? AppColors.struck : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '$day',
                style: theme.textTheme.labelSmall!.copyWith(
                  fontSize: 11,
                  color: isUnavailable ? AppColors.struckText : AppColors.ink,
                  decoration: isUnavailable
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                  fontWeight: isUnavailable ? FontWeight.w500 : FontWeight.w400,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class PriceBox extends StatelessWidget {
  const PriceBox({super.key, required this.artist});

  final Artist artist;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: AppRadii.infoBox,
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PriceText(price: artist.priceFrom, prefix: '', suffix: ' per event'),
          if (artist.priceNote.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              artist.priceNote,
              style: theme.textTheme.bodySmall!.copyWith(
                color: AppColors.muted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
