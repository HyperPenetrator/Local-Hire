import 'package:dhulia/features/artists/domain/artist_model.dart';

/// Returns `true` when [artist] is available on [date] (ISO yyyy-mm-dd).
bool isAvailable(Artist artist, String date) => !artist.unavailableDates.contains(date);

/// Filters applied on the discovery (home/search) artist lists.
///
/// District and name search are passed to the server query; everything else is
/// applied in memory on each 20-artist page.
class DiscoveryFilters {
  const DiscoveryFilters({
    this.district,
    this.categories = const [],
    this.groupSize,
    this.priceMax,
    this.namePrefix,
    this.eventDate,
  });

  /// District queried on the server via `array-contains`.
  final String? district;

  /// Category ARB keys; an artist matches when it has any of them.
  final List<String> categories;

  /// Group size ARB key.
  final String? groupSize;

  /// Maximum starting price (Rs.).
  final int? priceMax;

  /// Name prefix matched on `nameLower`. When set, it replaces the district
  /// query on the server (Firestore allows only one `array-contains` per query).
  final String? namePrefix;

  /// Event date (ISO yyyy-mm-dd); artists unavailable on this date are hidden.
  /// Applied in memory since Firestore cannot query "array does not contain".
  final String? eventDate;

  DiscoveryFilters copyWith({
    String? district,
    List<String>? categories,
    String? groupSize,
    int? priceMax,
    String? namePrefix,
    String? eventDate,
  }) {
    return DiscoveryFilters(
      district: district ?? this.district,
      categories: categories ?? this.categories,
      groupSize: groupSize ?? this.groupSize,
      priceMax: priceMax ?? this.priceMax,
      namePrefix: namePrefix ?? this.namePrefix,
      eventDate: eventDate ?? this.eventDate,
    );
  }
}

/// Query note (docs/02-features-screens.md 5.3): Firestore allows only one
/// `array-contains` per query, so district is the only filter pushed to the
/// server (`arrayContains` on `districts`). Category, group size, budget and
/// event date are applied in memory on each page with [applyInMemoryFilters],
/// so a page can return fewer than 20 matches; the provider fetches up to 3
/// more pages when too few results remain. Name search uses a prefix match on
/// `nameLower` and takes the place of the district query. Hidden artists are
/// always excluded, both on the server and here.
List<Artist> applyInMemoryFilters(List<Artist> artists, DiscoveryFilters filters) {
  return artists.where((artist) {
    if (artist.hidden) return false;
    if (filters.eventDate != null && !isAvailable(artist, filters.eventDate!)) {
      return false;
    }
    if (filters.categories.isNotEmpty) {
      final matches =
          filters.categories.any((category) => artist.categories.contains(category));
      if (!matches) return false;
    }
    if (filters.groupSize != null && artist.groupSize != filters.groupSize) {
      return false;
    }
    if (filters.priceMax != null && artist.priceFrom > filters.priceMax!) {
      return false;
    }
    return true;
  }).toList();
}
