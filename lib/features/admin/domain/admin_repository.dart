import 'package:dhulia/features/admin/domain/report_model.dart';
import 'package:dhulia/features/artists/domain/artist_repository.dart';

abstract class AdminRepository {
  /// Whether [uid] has a document in the `admins` collection.
  Future<bool> isAdmin(String uid);

  /// One page (up to 20) of unverified, non-hidden artists with a completed
  /// profile. Uses one-time reads; [startAfter] is the name of the last
  /// artist on the previous page.
  Future<ArtistPage> getPendingVerification({
    int limit = 20,
    String? startAfter,
  });

  /// One page (up to 20) of hidden artists, newest name order. Uses one-time
  /// reads; [startAfter] is the name of the last artist on the previous page.
  Future<ArtistPage> getHiddenArtists({
    int limit = 20,
    String? startAfter,
  });

  /// One page (up to 20) of reports, newest first. [startAfter] is the
  /// createdAt of the last report on the previous page.
  Future<AdminReportPage> getReports({
    int limit = 20,
    DateTime? startAfter,
  });

  /// Sets the `verified` flag on an artist. Admins only (enforced by rules).
  Future<void> setVerified(String artistId, bool verified);

  /// Sets the `hidden` flag on an artist. Admins only (enforced by rules).
  Future<void> setHidden(String artistId, bool hidden);
}

/// Creates a report. Customers may call this; rules prevent them from reading,
/// updating or deleting the report.
abstract class ReportRepository {
  Future<void> createReport({
    required String reportId,
    required String artistId,
    required String reporterId,
    required ReportReason reason,
    required String note,
  });
}