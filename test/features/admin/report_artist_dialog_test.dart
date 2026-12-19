import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dhulia/features/admin/data/fake_report_repository.dart';
import 'package:dhulia/features/admin/domain/report_model.dart';
import 'package:dhulia/features/admin/presentation/report_artist_dialog.dart';
import 'package:dhulia/l10n/app_localizations.dart';

Widget _host(FakeReportRepository repository) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Center(
        child: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              await showReportArtistDialog(
                context,
                artistId: 'artist123',
                reporterId: 'customer789',
                reportRepository: repository,
              );
            },
            child: const Text('Open report'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('ReportArtistDialog', () {
    testWidgets('requires a reason before submitting', (WidgetTester tester) async {
      final repository = FakeReportRepository();

      await tester.pumpWidget(_host(repository));
      await tester.tap(find.text('Open report'));
      await tester.pumpAndSettle();

      expect(find.text('Report profile'), findsOneWidget);

      await tester.tap(find.text('Submit report'));
      await tester.pump();

      expect(find.text('Please choose a reason'), findsOneWidget);
      expect(repository.created, isEmpty);
      expect(find.text('Report profile'), findsOneWidget);
    });

    testWidgets('submits a report with a selected reason and note', (WidgetTester tester) async {
      final repository = FakeReportRepository();

      await tester.pumpWidget(_host(repository));
      await tester.tap(find.text('Open report'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(DropdownButton<ReportReason>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Spam or misleading content').last);
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Fake profile');

      await tester.tap(find.text('Submit report'));
      await tester.pumpAndSettle();

      expect(repository.created, hasLength(1));
      final report = repository.created.single;
      expect(report.artistId, 'artist123');
      expect(report.reporterId, 'customer789');
      expect(report.reason, ReportReason.spam);
      expect(report.note, 'Fake profile');
      expect(report.id, hasLength(36));
      expect(find.text('Report profile'), findsNothing);
    });

    testWidgets('accepts a note of exactly 200 characters', (WidgetTester tester) async {
      final repository = FakeReportRepository();
      final note = 'a' * 200;

      await tester.pumpWidget(_host(repository));
      await tester.tap(find.text('Open report'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(DropdownButton<ReportReason>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Other').last);
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), note);
      await tester.tap(find.text('Submit report'));
      await tester.pumpAndSettle();

      expect(repository.created, hasLength(1));
      expect(repository.created.single.note, note);
    });
  });
}