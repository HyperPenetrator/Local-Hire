import 'package:dhulia/features/admin/domain/admin_repository.dart';
import 'package:dhulia/features/admin/domain/report_model.dart';

/// In-memory [ReportRepository] for widget tests.
class FakeReportRepository implements ReportRepository {
  final List<Report> created = [];
  Object? error;

  @override
  Future<void> createReport({
    required String reportId,
    required String artistId,
    required String reporterId,
    required ReportReason reason,
    required String note,
  }) async {
    if (error != null) throw error!;
    created.add(Report(
      id: reportId,
      artistId: artistId,
      reporterId: reporterId,
      reason: reason,
      note: note,
      createdAt: DateTime.now(),
    ));
  }
}