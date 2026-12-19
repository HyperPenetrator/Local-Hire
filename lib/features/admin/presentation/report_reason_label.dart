import 'package:dhulia/features/admin/domain/report_model.dart';
import 'package:dhulia/l10n/app_localizations.dart';

String reportReasonLabel(ReportReason reason, AppLocalizations l10n) {
  return switch (reason) {
    ReportReason.spam => l10n.reportReasonSpam,
    ReportReason.inappropriate => l10n.reportReasonInappropriate,
    ReportReason.fakeProfile => l10n.reportReasonFakeProfile,
    ReportReason.harassment => l10n.reportReasonHarassment,
    ReportReason.wrongArtist => l10n.reportReasonWrongArtist,
    ReportReason.other => l10n.reportReasonOther,
  };
}