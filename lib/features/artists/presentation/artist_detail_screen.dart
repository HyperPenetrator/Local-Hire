import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:dhulia/core/errors/app_error.dart';
import 'package:dhulia/features/artists/domain/artist_model.dart';
import 'package:dhulia/features/artists/domain/photo_model.dart';
import 'package:dhulia/features/artists/presentation/artist_card.dart';
import 'package:dhulia/features/artists/presentation/artist_profile_editor_screen.dart';
import 'package:dhulia/l10n/app_localizations.dart';

class ArtistDetailScreen extends ConsumerWidget {
  const ArtistDetailScreen({super.key, required this.artistId});

  final String artistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artistAsync = ref.watch(artistProfileProvider(artistId));
    final photosAsync = ref.watch(artistPhotosProvider(artistId));

    return Scaffold(
      appBar: AppBar(
        title: artistAsync.maybeWhen(
          data: (artist) => artist == null ? null : Text(artist.name),
          orElse: () => null,
        ),
      ),
      body: artistAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) {
          final l10n = AppLocalizations.of(context);
          final appError = error is AppError ? error : mapFirebaseException(error);
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(appError.localizedMessage(l10n), textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => ref.invalidate(artistProfileProvider(artistId)),
                  child: Text(l10n.retry),
                ),
              ],
            ),
          );
        },
        data: (artist) {
          if (artist == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.people_outline, size: 48, color: Colors.grey),
                  const SizedBox(height: 12),
                  Text(AppLocalizations.of(context).errorNotFound, style: const TextStyle(fontSize: 16)),
                ],
              ),
            );
          }
          return DetailContent(artist: artist, photosAsync: photosAsync, artistId: artistId);
        },
      ),
    );
  }
}

class DetailContent extends StatelessWidget {
  const DetailContent({super.key, required this.artist, required this.photosAsync, required this.artistId});

  final Artist artist;
  final AsyncValue<List<Photo>> photosAsync;
  final String artistId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            children: [
              PhotoGallery(artist: artist, photosAsync: photosAsync),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(artist.name, style: theme.textTheme.headlineSmall)),
                        if (artist.verified)
                          Chip(
                            label: Text(l10n.verifiedBadge, style: const TextStyle(fontSize: 11)),
                            avatar: const Icon(Icons.verified, size: 16),
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        if (artist.categories.isNotEmpty)
                          Chip(label: Text(categoryLabel(artist.categories.first, l10n))),
                        if (artist.districts.isNotEmpty) Chip(label: Text(artist.districts.first)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    InfoRow(label: l10n.priceLabel,
                        value: '${l10n.priceStarting(artist.priceFrom.toString())}'
                            '${artist.priceNote.isNotEmpty ? ' \u2022 ${artist.priceNote}' : ''}'),
                    if (artist.languages.isNotEmpty)
                      InfoRow(label: l10n.languagesLabel, value: artist.languages.join(', ')),
                    const SizedBox(height: 16),
                    Text(l10n.aboutLabel, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text(artist.bio.isNotEmpty ? artist.bio : '\u2014', style: const TextStyle(fontSize: 14)),
                    if (artist.videoLinks.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(l10n.videosLabel, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 6),
                      ...artist.videoLinks.map((link) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: ListTile(
                              title: Text(link, style: const TextStyle(fontSize: 14)),
                              trailing: const Icon(Icons.open_in_new, size: 18),
                              onTap: () => _launchExternal(context, link),
                            ),
                          )),
                    ],
                    const SizedBox(height: 16),
                    Text(l10n.availabilityLabel, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 6),
                    if (artist.unavailableDates.isNotEmpty)
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: artist.unavailableDates.map((date) {
                          return Chip(
                            label: Text(date, style: const TextStyle(fontSize: 12)),
                            avatar: const Icon(Icons.event_busy, size: 16),
                            backgroundColor: theme.colorScheme.errorContainer,
                            labelStyle: TextStyle(
                              color: theme.colorScheme.onErrorContainer,
                              fontSize: 12,
                            ),
                          );
                        }).toList(),
                      )
                    else
                      Text(l10n.availabilityAvailableAllDates,
                          style: TextStyle(fontSize: 14, color: theme.colorScheme.onSurfaceVariant)),
                    const SizedBox(height: 16),
                    Text(l10n.reviewsLabel, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(l10n.reviewsEmpty,
                            style: TextStyle(fontSize: 14, color: theme.colorScheme.onSurfaceVariant)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: artist.phone.isNotEmpty
                                ? () => _launchExternal(context, 'tel:${artist.phone}')
                                : null,
                            child: Text(l10n.callButton),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: artist.whatsapp.isNotEmpty
                                ? () => _launchExternal(context, 'https://wa.me/${artist.whatsapp}')
                                : null,
                            child: Text(l10n.whatsappButton),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          GoRouter.of(context).push('/booking/request/$artistId');
                        },
                        child: Text(l10n.sendBookingRequest),
                      ),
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

class PhotoGallery extends ConsumerStatefulWidget {
  const PhotoGallery({super.key, required this.artist, required this.photosAsync});

  final Artist artist;
  final AsyncValue<List<Photo>> photosAsync;

  @override
  ConsumerState<PhotoGallery> createState() => _PhotoGalleryState();
}

class _PhotoGalleryState extends ConsumerState<PhotoGallery> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SizedBox(
      height: 200,
      child: widget.photosAsync.when(
        data: (photos) {
          final imageCount = photos.isNotEmpty ? photos.length : (widget.artist.coverThumb != null ? 1 : 0);
          if (imageCount == 0) {
            return const Center(
              child: Icon(Icons.photo, size: 48, color: Colors.grey),
            );
          }
          return Stack(
            children: [
              PageView.builder(
                itemCount: imageCount,
                onPageChanged: (index) => setState(() => _page = index),
                itemBuilder: (context, index) {
                  if (photos.isEmpty) {
                    return Image.memory(widget.artist.coverThumb!, fit: BoxFit.cover, width: double.infinity);
                  }
                  final photo = photos[index];
                  return InkWell(
                    onTap: () => _showFullScreen(context, photo.full),
                    child: Image.memory(photo.full, fit: BoxFit.cover, width: double.infinity),
                  );
                },
              ),
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  color: Colors.black54,
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Text(l10n.photoCounter('${_page + 1}', '$imageCount'),
                      style: const TextStyle(color: Colors.white, fontSize: 12)),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Icon(Icons.error_outline, color: Colors.grey)),
      ),
    );
  }

  void _showFullScreen(BuildContext context, Uint8List full) {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        child: Column(
          children: [
            Row(children: [
              IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(dialogContext)),
              const Expanded(child: SizedBox()),
            ]),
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

class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          style: TextStyle(fontSize: 14, color: theme.colorScheme.onSurface),
          children: [
            TextSpan(text: '$label: ', style: TextStyle(fontWeight: FontWeight.w600, color: theme.colorScheme.onSurfaceVariant)),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}
