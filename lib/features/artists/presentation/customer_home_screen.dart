import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:dhulia/core/errors/app_error.dart';
import 'package:dhulia/core/utils/formatters.dart';
import 'package:dhulia/core/utils/stale_label.dart';
import 'package:dhulia/core/widgets.dart';
import 'package:dhulia/features/artists/data/static_data.dart';
import 'package:dhulia/features/artists/domain/artist_filter.dart';
import 'package:dhulia/features/artists/domain/artist_model.dart';
import 'package:dhulia/features/artists/presentation/home_artists_provider.dart';
import 'package:dhulia/features/home/presentation/home_banner_provider.dart';
import 'package:dhulia/l10n/app_localizations.dart';

class CustomerHomeScreen extends ConsumerStatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  ConsumerState<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends ConsumerState<CustomerHomeScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    initializeDateFormatting();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels < position.maxScrollExtent - 200) return;
    final current = ref.read(homeArtistsProvider).valueOrNull;
    if (current == null || !current.hasMore || current.isLoadingMore) return;
    ref
        .read(homeArtistsProvider.notifier)
        .loadMore(filters: ref.read(discoveryFiltersProvider));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final asyncState = ref.watch(homeArtistsProvider);
    final filters = ref.watch(discoveryFiltersProvider);
    final districtsAsync = ref.watch(districtDataProvider);

    return Scaffold(
      backgroundColor: AppColors.bone,
      appBar: _buildAppBar(l10n),
      body: Column(
        children: [
          const GamosaBand(),
          _buildHomeBanner(),
          Expanded(
            child: ListView(
              controller: _scrollController,
              padding: EdgeInsets.zero,
              children: [
                _buildTitle(l10n),
                _buildSearchField(l10n),
                _buildCategoryChips(l10n, filters),
                _buildFilterButtons(l10n, filters, districtsAsync),
                _buildArtistList(l10n, asyncState, ref),
              ],
            ),
          ),
          _buildBottomNav(),
        ],
      ),
    );
  }

  AppBar _buildAppBar(AppLocalizations l10n) {
    return AppBar(
      backgroundColor: AppColors.paper,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleSpacing: AppSpacing.screenSide,
      title: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(
          l10n.appName,
          style: TextStyle(
            fontFamily: AppFonts.heading,
            fontSize: AppTextSizes.wordmark,
            color: AppColors.red,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      actions: const [LanguagePills(), SizedBox(width: AppSpacing.screenSide)],
    );
  }

  Widget _buildHomeBanner() {
    final banner = ref.watch(homeBannerProvider).valueOrNull;
    if (banner == null || !banner.isVisible) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      color: AppColors.amber,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenSide,
        vertical: 10,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            banner.title,
            style: TextStyle(
              fontFamily: AppFonts.body,
              fontSize: AppTextSizes.bodyMd,
              fontWeight: FontWeight.w600,
              color: AppColors.amberText,
            ),
          ),
          if (banner.subtitle.isNotEmpty)
            Text(
              banner.subtitle,
              style: TextStyle(
                fontFamily: AppFonts.body,
                fontSize: AppTextSizes.bodySm,
                color: AppColors.amberText,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTitle(AppLocalizations l10n) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenSide,
        AppSpacing.appBarBottom,
        AppSpacing.screenSide,
        AppSpacing.appBarBottom,
      ),
      child: Text(
        l10n.homeTitle,
        style: TextStyle(
          fontFamily: AppFonts.heading,
          fontSize: AppTextSizes.screenTitle,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
          height: AppLineHeights.screenTitle,
        ),
      ),
    );
  }

  Widget _buildSearchField(AppLocalizations l10n) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenSide,
        0,
        AppSpacing.screenSide,
        10,
      ),
      child: SearchField(
        controller: _searchController,
        hintText: l10n.searchHint,
        onChanged: (value) {
          ref
              .read(discoveryFiltersProvider.notifier)
              .setNamePrefix(value.isEmpty ? null : value.trim());
        },
        onSubmitted: (value) {
          ref
              .read(discoveryFiltersProvider.notifier)
              .setNamePrefix(value.isEmpty ? null : value.trim());
        },
        onClear: () {
          _searchController.clear();
          ref.read(discoveryFiltersProvider.notifier).setNamePrefix(null);
        },
      ),
    );
  }

  Widget _buildCategoryChips(AppLocalizations l10n, DiscoveryFilters filters) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenSide,
        0,
        AppSpacing.screenSide,
        10,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            CategoryChip(
              label: l10n.filterAll,
              isSelected: filters.categories.isEmpty,
              onTap: () =>
                  ref.read(discoveryFiltersProvider.notifier).clearFilters(),
            ),
            const SizedBox(width: AppSpacing.chipGap),
            ...artistCategories.map((key) {
              final selected = filters.categories.contains(key);
              return Padding(
                padding: const EdgeInsets.only(right: AppSpacing.chipGap),
                child: CategoryChip(
                  label: categoryLabel(key, l10n),
                  isSelected: selected,
                  onTap: () => ref
                      .read(discoveryFiltersProvider.notifier)
                      .toggleCategory(key),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterButtons(
    AppLocalizations l10n,
    DiscoveryFilters filters,
    AsyncValue<DistrictData> districtsAsync,
  ) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenSide,
        0,
        AppSpacing.screenSide,
        12,
      ),
      child: districtsAsync.when(
        data: (districtData) {
          final filters = <Widget>[];
          if (_selectedDistrict != null && _selectedDistrict!.isNotEmpty) {
            filters.add(
              FilterButton(
                label: _selectedDistrict!,
                onTap: () {
                  setState(() => _selectedDistrict = null);
                  ref.read(discoveryFiltersProvider.notifier).setDistrict(null);
                },
              ),
            );
          }
          if (_selectedEventDate != null) {
            filters.add(
              FilterButton(
                label:
                    '${_selectedEventDate!.year}-${_selectedEventDate!.month.toString().padLeft(2, '0')}-${_selectedEventDate!.day.toString().padLeft(2, '0')}',
                onTap: () {
                  setState(() => _selectedEventDate = null);
                  ref
                      .read(discoveryFiltersProvider.notifier)
                      .setEventDate(null);
                },
              ),
            );
          }
          if (_selectedPriceMax != null) {
            filters.add(
              FilterButton(
                label: 'Up to ₹$_selectedPriceMax',
                onTap: () {
                  setState(() => _selectedPriceMax = null);
                  ref.read(discoveryFiltersProvider.notifier).setPriceMax(null);
                },
              ),
            );
          }
          if (filters.isEmpty) {
            return const SizedBox.shrink();
          }
          return Wrap(spacing: 6, runSpacing: 6, children: filters);
        },
        loading: () => const SizedBox.shrink(),
        error: (_, _) => const SizedBox.shrink(),
      ),
    );
  }

  String? _selectedDistrict;
  DateTime? _selectedEventDate;
  int? _selectedPriceMax;

  Widget _buildArtistList(
    AppLocalizations l10n,
    AsyncValue<HomeArtistsState> asyncState,
    WidgetRef ref,
  ) {
    return asyncState.when(
      data: (state) => _buildListContent(l10n, state, ref),
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.cardInnerMax),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, _) {
        final appError = error is AppError
            ? error
            : mapFirebaseException(error);
        return _buildErrorState(l10n, appError.localizedMessage(l10n), ref);
      },
    );
  }

  Widget _buildListContent(
    AppLocalizations l10n,
    HomeArtistsState state,
    WidgetRef ref,
  ) {
    if (state.isLoadingMore && state.artists.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.cardInnerMax),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (state.offlineEmpty) {
      return _buildErrorState(
        l10n,
        l10n.offlineEmpty,
        ref,
        icon: Icons.wifi_off,
      );
    }

    if (state.error != null) {
      return _buildErrorState(l10n, state.error!.localizedMessage(l10n), ref);
    }

    if (state.artists.isEmpty) {
      return _buildErrorState(
        l10n,
        l10n.noArtists,
        ref,
        icon: Icons.people_outline,
      );
    }

    return Column(
      children: [
        if (state.isFromCache && state.lastUpdated != null)
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: StaleLabel(lastUpdated: state.lastUpdated!),
          ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: state.artists.length + (state.hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == state.artists.length) {
              if (state.isLoadingMore) {
                return const Padding(
                  padding: EdgeInsets.all(AppSpacing.cardInnerMax),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              return Padding(
                padding: const EdgeInsets.all(AppSpacing.cardInnerMax),
                child: Center(
                  child: TextButton(
                    onPressed: state.hasMore
                        ? () => ref
                            .read(homeArtistsProvider.notifier)
                            .loadMore(
                              filters: ref.read(discoveryFiltersProvider),
                            )
                        : null,
                    child: Text(l10n.loadMore),
                  ),
                ),
              );
            }
            return _ArtistCardItem(
              artist: state.artists[index],
              onTap: () => context.push('/artist/${state.artists[index].id}'),
            );
          },
        ),
      ],
    );
  }

  Widget _buildErrorState(
    AppLocalizations l10n,
    String message,
    WidgetRef ref, {
    IconData? icon,
  }) {
    return SizedBox(
      height: 200,
      child: Center(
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
              onPressed: () => ref
                  .read(homeArtistsProvider.notifier)
                  .refresh(filters: ref.read(discoveryFiltersProvider)),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return AppBottomNavigation(
      variant: BottomNavVariant.customer,
      currentIndex: 0,
    );
  }
}

class _ArtistCardItem extends StatelessWidget {
  const _ArtistCardItem({required this.artist, this.onTap});

  final Artist artist;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final hasPhoto = artist.coverThumb != null && artist.coverThumb!.isNotEmpty;
    final gradientIndex = artist.categories.isNotEmpty
        ? artistCategories.indexOf(artist.categories.first) %
            AppGradients.photoPlaceholders.length
        : 0;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.cardInnerMax),
      child: Row(
        children: [
          AppCardPhoto(
            child: hasPhoto
                ? Image.memory(
                    artist.coverThumb!,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  )
                : PhotoPlaceholder(
                    category: artist.categories.isNotEmpty
                        ? artist.categories.first
                        : 'categoryOther',
                    gradientIndex: gradientIndex,
                  ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        artist.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.headlineSmall!.copyWith(
                          fontSize: AppTextSizes.cardTitle,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (artist.verified) const VerifiedBadge(),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${categoryLabel(artist.categories.isNotEmpty ? artist.categories.first : null, l10n)}'
                  '${artist.districts.isNotEmpty ? ' \u2022 ${artist.districts.map((d) => formatDistrict(d)).join(", ")}' : ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall!.copyWith(
                    fontSize: AppTextSizes.meta,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    RatingText(
                      rating: artist.averageRating,
                      count: artist.ratingCount,
                    ),
                    const SizedBox(width: 8),
                    PriceText(price: artist.priceFrom),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
