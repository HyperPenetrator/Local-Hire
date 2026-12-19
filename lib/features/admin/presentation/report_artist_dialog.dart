import 'dart:async';

import 'package:flutter/material.dart';

import 'package:dhulia/core/theme/app_tokens.dart';
import 'package:dhulia/core/utils/id_generator.dart';
import 'package:dhulia/features/admin/domain/admin_repository.dart';
import 'package:dhulia/features/admin/domain/report_model.dart';
import 'package:dhulia/features/admin/presentation/report_reason_label.dart';
import 'package:dhulia/l10n/app_localizations.dart';

/// Shows the report form for an artist profile. The write is Firestore-queued
/// (offline-safe); the dialog closes optimistically and reports a failure only
/// if the queue rejects the write.
class ReportArtistDialog extends StatefulWidget {
  const ReportArtistDialog({
    super.key,
    required this.artistId,
    required this.reporterId,
    required this.reportRepository,
  });

  final String artistId;
  final String reporterId;
  final ReportRepository reportRepository;

  @override
  State<ReportArtistDialog> createState() => _ReportArtistDialogState();
}

class _ReportArtistDialogState extends State<ReportArtistDialog> {
  final TextEditingController _noteController = TextEditingController();
  ReportReason? _reason;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    if (_reason == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.reportReasonRequired)),
      );
      return;
    }
    final note = _noteController.text.trim();
    if (note.length > 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.reportError)),
      );
      return;
    }

    final reportId = const IdGenerator().generate();
    try {
      unawaited(widget.reportRepository
          .createReport(
            reportId: reportId,
            artistId: widget.artistId,
            reporterId: widget.reporterId,
            reason: _reason!,
            note: note,
          )
          .catchError((Object error) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context).reportError),
              ),
            );
          }));
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.reportError)),
      );
      return;
    }

    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
      title: Text(l10n.reportTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.reportReasonLabel,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            InputDecorator(
              decoration: InputDecoration(
                labelText: l10n.reportReasonLabel,
                border: OutlineInputBorder(
                  borderRadius: AppRadii.formField,
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<ReportReason>(
                  value: _reason,
                  isExpanded: true,
                  hint: Text(l10n.reportReasonHint),
                  items: ReportReason.values
                      .map(
                        (reason) => DropdownMenuItem(
                          value: reason,
                          child: Text(reportReasonLabel(reason, l10n)),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _reason = value),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _noteController,
              maxLength: 200,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: l10n.reportNoteLabel,
                hintText: l10n.reportNoteHint,
                border: OutlineInputBorder(
                  borderRadius: AppRadii.formField,
                ),
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancelButton),
        ),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.red,
            foregroundColor: AppColors.paper,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadii.primaryButton,
            ),
          ),
          child: Text(l10n.reportSubmit),
        ),
      ],
    );
  }
}

Future<bool?> showReportArtistDialog(
  BuildContext context, {
  required String artistId,
  required String reporterId,
  required ReportRepository reportRepository,
}) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => ReportArtistDialog(
      artistId: artistId,
      reporterId: reporterId,
      reportRepository: reportRepository,
    ),
  );
}