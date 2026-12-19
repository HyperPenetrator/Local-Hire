import 'package:dhulia/features/admin/domain/admin_repository.dart';
import 'package:dhulia/features/admin/domain/report_model.dart';
import 'package:dhulia/features/artists/domain/artist_model.dart';
import 'package:dhulia/features/artists/domain/artist_repository.dart';

/// In-memory [AdminRepository] for widget tests.
class FakeAdminRepository implements AdminRepository {
  FakeAdminRepository({
    required this.isAdminValue,
    List<Artist>? artists,
    List<Report>? reports,
    Map<String, String>? artistNames,
  })  : _artists = [...?artists],
        _reports = [...?reports],
        _artistNames = {...?artistNames};

  final bool isAdminValue;

  final List<Artist> _artists;
  final List<Report> _reports;
  final Map<String, String> _artistNames;

  int setVerifiedCalls = 0;
  int setHiddenCalls = 0;
  final List<String> verifiedUpdates = [];
  final List<String> hiddenUpdates = [];

  @override
  Future<bool> isAdmin(String uid) async => isAdminValue;

  List<Artist> get _pending {
    return _artists
        .where((artist) =>
            !artist.verified &&
            !artist.hidden &&
            _isCompleteProfile(artist))
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  List<Artist> get _hidden {
    return _artists
        .where((artist) => artist.hidden)
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  static bool _isCompleteProfile(Artist artist) {
    return artist.name.trim().isNotEmpty &&
        artist.categories.isNotEmpty &&
        artist.districts.isNotEmpty &&
        artist.priceFrom > 0 &&
        artist.photosCount > 0;
  }

  ArtistPage _page(List<Artist> all, int limit, String? startAfter) {
    final start =
        startAfter == null ? 0 : all.indexWhere((a) => a.name == startAfter) + 1;
    final page = all.skip(start).take(limit).toList();
    return ArtistPage(
      artists: page,
      lastCursor: page.isEmpty ? null : page.last.name,
      hasMore: start + page.length < all.length,
    );
  }

  @override
  Future<ArtistPage> getPendingVerification({
    int limit = 20,
    String? startAfter,
  }) async {
    return _page(_pending, limit, startAfter);
  }

  @override
  Future<ArtistPage> getHiddenArtists({
    int limit = 20,
    String? startAfter,
  }) async {
    return _page(_hidden, limit, startAfter);
  }

  @override
  Future<AdminReportPage> getReports({
    int limit = 20,
    DateTime? startAfter,
  }) async {
    final sorted = [..._reports]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final start =
        startAfter == null ? 0 : sorted.indexWhere((r) => r.createdAt == startAfter) + 1;
    final page = sorted.skip(start).take(limit).toList();
    return AdminReportPage(
      reports: page
          .map((report) => AdminReport(
                report: report,
                artistName: _artistNames[report.artistId] ?? report.artistId,
              ))
          .toList(),
      lastCursor: page.isEmpty ? null : page.last.createdAt,
      hasMore: start + page.length < sorted.length,
    );
  }

  @override
  Future<void> setVerified(String artistId, bool verified) async {
    setVerifiedCalls++;
    verifiedUpdates.add(artistId);
    final index = _artists.indexWhere((artist) => artist.id == artistId);
    if (index >= 0) {
      _artists[index] = _artists[index].copyWith(verified: verified);
    }
  }

  @override
  Future<void> setHidden(String artistId, bool hidden) async {
    setHiddenCalls++;
    hiddenUpdates.add(artistId);
    final index = _artists.indexWhere((artist) => artist.id == artistId);
    if (index >= 0) {
      _artists[index] = _artists[index].copyWith(hidden: hidden);
    }
  }
}