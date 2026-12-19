import 'package:cloud_firestore/cloud_firestore.dart';

/// Reasons a customer can give when reporting an artist profile.
enum ReportReason {
  spam('spam'),
  inappropriate('inappropriate'),
  fakeProfile('fakeProfile'),
  harassment('harassment'),
  wrongArtist('wrongArtist'),
  other('other');

  const ReportReason(this.value);

  final String value;

  static ReportReason fromValue(String? value) {
    for (final reason in values) {
      if (reason.value == value) return reason;
    }
    return ReportReason.other;
  }
}

/// A report against an artist profile, stored at `reports/{reportId}`.
///
/// The document is written by a customer with a client-generated id. Customers
/// can create reports but cannot read, update or delete them; only admins can
/// read them. The optional [note] is limited to 200 characters.
class Report {
  const Report({
    required this.id,
    required this.artistId,
    required this.reporterId,
    required this.reason,
    required this.createdAt,
    this.note = '',
  });

  final String id;
  final String artistId;
  final String reporterId;
  final ReportReason reason;
  final String note;
  final DateTime createdAt;

  factory Report.fromMap(String id, Map<String, dynamic> map) {
    return Report(
      id: id,
      artistId: map['artistId'] as String? ?? '',
      reporterId: map['reporterId'] as String? ?? '',
      reason: ReportReason.fromValue(map['reason'] as String?),
      note: map['note'] as String? ?? '',
      createdAt:
          (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'artistId': artistId,
      'reporterId': reporterId,
      'reason': reason.value,
      if (note.isNotEmpty) 'note': note,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

/// A report together with the name of the artist it targets, resolved by the
/// admin screen. [report] is the stored document; [artistName] may be a stable
/// fallback when the artist document is unavailable.
class AdminReport {
  const AdminReport({
    required this.report,
    required this.artistName,
  });

  final Report report;
  final String artistName;
}

/// One page of reports for the admin screen.
class AdminReportPage {
  const AdminReportPage({
    required this.reports,
    required this.lastCursor,
    required this.hasMore,
  });

  final List<AdminReport> reports;

  /// `createdAt` of the last report on this page, used as the pagination
  /// cursor (`startAfter` on `createdAt` descending).
  final DateTime? lastCursor;

  final bool hasMore;
}