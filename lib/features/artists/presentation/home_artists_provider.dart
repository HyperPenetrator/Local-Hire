import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dhulia/core/errors/app_error.dart';
import 'package:dhulia/core/routing/locale_controller.dart';
import 'package:dhulia/features/artists/domain/artist_filter.dart';
import 'package:dhulia/features/artists/domain/artist_model.dart';
import 'package:dhulia/features/artists/domain/artist_repository.dart';
import 'package:dhulia/main.dart' as app_main;

class HomeArtistsState {
  const HomeArtistsState({
    this.artists = const [],
    this.lastCursor,
    this.hasMore = false,
    this.pageCount = 0,
    this.isFromCache = false,
    this.lastUpdated,
    this.isLoadingMore = false,
    this.error,
    this.offlineEmpty = false,
  });

  final List<Artist> artists;
  final String? lastCursor;
  final bool hasMore;
  final int pageCount;
  final bool isFromCache;
  final DateTime? lastUpdated;
  final bool isLoadingMore;
  final AppError? error;
  final bool offlineEmpty;

  HomeArtistsState copyWith({
    List<Artist>? artists,
    String? lastCursor,
    bool? hasMore,
    int? pageCount,
    bool isFromCache = false,
    DateTime? lastUpdated,
    bool? isLoadingMore,
    AppError? error,
    bool? offlineEmpty,
  }) {
    return HomeArtistsState(
      artists: artists ?? this.artists,
      lastCursor: lastCursor ?? this.lastCursor,
      hasMore: hasMore ?? this.hasMore,
      pageCount: pageCount ?? this.pageCount,
      isFromCache: isFromCache,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error ?? this.error,
      offlineEmpty: offlineEmpty ?? this.offlineEmpty,
    );
  }
}

class _FetchResult {
  const _FetchResult({
    required this.artists,
    required this.lastCursor,
    required this.hasMore,
  });

  final List<Artist> artists;
  final String? lastCursor;
  final bool hasMore;
}

class HomeArtistsNotifier extends AsyncNotifier<HomeArtistsState> {
  ArtistRepository get _repository => ref.read(app_main.artistRepositoryProvider);
  SharedPreferences get _prefs => ref.read(app_main.sharedPreferencesProvider);

  static const int _kPageSize = 20;
  static const int _kMaxPages = 4;

  @override
  Future<HomeArtistsState> build() async {
    final filters = ref.watch(discoveryFiltersProvider);

    // Cache first: repeat visits show cached artists instantly.
    final cached = await _readCache(filters);
    if (cached != null) return cached;

    return _fetchFromServer(filters, null);
  }

  String _lastUpdatedKey(DiscoveryFilters filters) {
    return 'discovery_last_updated_'
        '${filters.district ?? '-'}'
        '|${filters.categories.join(',')}'
        '|${filters.groupSize ?? '-'}'
        '|${filters.priceMax ?? '-'}'
        '|${filters.namePrefix ?? '-'}'
        '|${filters.eventDate ?? '-'}';
  }

  DateTime? _readLastUpdated(String key) {
    final ms = _prefs.getInt(key);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> _writeLastUpdated(String key) async {
    await _prefs.setInt(key, DateTime.now().millisecondsSinceEpoch);
  }

  /// Reads the first page from the Firestore cache. Returns null on a miss.
  Future<HomeArtistsState?> _readCache(DiscoveryFilters filters) async {
    final key = _lastUpdatedKey(filters);
    try {
      final page = await _repository.getArtistsPage(
        district: filters.district,
        namePrefix: filters.namePrefix,
        categories: filters.categories,
        groupSize: filters.groupSize,
        priceMax: filters.priceMax,
        startAfterCursor: null,
        options: const GetOptions(source: Source.cache),
      );
      if (page.artists.isEmpty) return null;
      return HomeArtistsState(
        artists: page.artists,
        lastCursor: page.lastCursor,
        hasMore: page.hasMore,
        pageCount: 1,
        isFromCache: true,
        lastUpdated: _readLastUpdated(key),
      );
    } catch (_) {
      return null;
    }
  }

  /// Fetches up to [_kMaxPages] pages from the server, applying in-memory
  /// filters on each page and fetching more pages when too few results remain.
  Future<HomeArtistsState> _fetchFromServer(
    DiscoveryFilters filters,
    String? startAfter,
  ) async {
    final previous = state.value;
    try {
      final result = await _fetchPages(filters, startAfter);
      final mergedArtists = previous != null && startAfter != null
          ? [...previous.artists, ...result.artists]
          : result.artists;
      await _writeLastUpdated(_lastUpdatedKey(filters));
      return HomeArtistsState(
        artists: mergedArtists,
        lastCursor: result.lastCursor,
        hasMore: result.hasMore,
        pageCount: (previous?.pageCount ?? 0) + 1,
        isFromCache: false,
        lastUpdated: DateTime.now(),
        error: null,
        offlineEmpty: false,
        isLoadingMore: false,
      );
    } on AppError catch (error) {
      final hasCache = previous != null && previous.artists.isNotEmpty;
      return HomeArtistsState(
        artists: hasCache ? previous.artists : const [],
        lastCursor: hasCache ? previous.lastCursor : null,
        hasMore: hasCache ? previous.hasMore : false,
        pageCount: previous?.pageCount ?? 0,
        isFromCache: previous?.isFromCache ?? false,
        lastUpdated: previous?.lastUpdated,
        isLoadingMore: false,
        error: hasCache ? null : error,
        offlineEmpty: startAfter == null && !hasCache && error is NetworkError,
      );
    }
  }

  Future<_FetchResult> _fetchPages(DiscoveryFilters filters, String? startAfter) async {
    final all = <Artist>[];
    var cursor = startAfter;
    bool hasMore = false;
    int pages = 0;

    do {
      final page = await _repository.getArtistsPage(
        district: filters.district,
        namePrefix: filters.namePrefix,
        categories: filters.categories,
        groupSize: filters.groupSize,
        priceMax: filters.priceMax,
        startAfterCursor: cursor,
        options: const GetOptions(source: Source.server),
      );
      all.addAll(page.artists);
      cursor = page.lastCursor;
      hasMore = page.hasMore;
      pages++;
    } while (all.length < _kPageSize && hasMore && pages < _kMaxPages);

    return _FetchResult(artists: all, lastCursor: cursor, hasMore: hasMore);
  }

  Future<void> refresh({required DiscoveryFilters filters}) async {
    state = const AsyncValue.loading();
    state = AsyncValue.data(await _fetchFromServer(filters, null));
  }

  Future<void> loadMore({required DiscoveryFilters filters}) async {
    final current = state.value;
    if (current == null || !current.hasMore || current.isLoadingMore) return;
    state = AsyncValue.data(current.copyWith(isLoadingMore: true));
    state = AsyncValue.data(await _fetchFromServer(filters, current.lastCursor));
  }
}

class DiscoveryFiltersNotifier extends Notifier<DiscoveryFilters> {
  @override
  DiscoveryFilters build() => const DiscoveryFilters();

  void setDistrict(String? district) {
    state = state.copyWith(district: district);
  }

  void toggleCategory(String category) {
    final categories = <String>{...state.categories};
    if (categories.contains(category)) {
      categories.remove(category);
    } else {
      categories.add(category);
    }
    state = state.copyWith(categories: categories.toList());
  }

  void setGroupSize(String? groupSize) {
    state = state.copyWith(groupSize: groupSize);
  }

  void setPriceMax(int? priceMax) {
    state = state.copyWith(priceMax: priceMax);
  }

  void setNamePrefix(String? namePrefix) {
    state = state.copyWith(namePrefix: namePrefix);
  }

  void setEventDate(String? eventDate) {
    state = state.copyWith(eventDate: eventDate);
  }

  void clearFilters() {
    state = const DiscoveryFilters();
  }
}

final discoveryFiltersProvider =
    NotifierProvider<DiscoveryFiltersNotifier, DiscoveryFilters>(DiscoveryFiltersNotifier.new);

final homeArtistsProvider =
    AsyncNotifierProvider<HomeArtistsNotifier, HomeArtistsState>(HomeArtistsNotifier.new);
