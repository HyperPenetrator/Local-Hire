import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dhulia/features/admin/data/fake_admin_repository.dart';
import 'package:dhulia/features/admin/domain/report_model.dart';
import 'package:dhulia/features/admin/presentation/admin_providers.dart';
import 'package:dhulia/features/admin/presentation/admin_screen.dart';
import 'package:dhulia/features/artists/domain/artist_model.dart';
import 'package:dhulia/l10n/app_localizations.dart';

Artist _pendingArtist() {
  return Artist(
    id: 'artist123',
    name: 'Test Artist',
    nameLower: 'test artist',
    categories: ['bihu'],
    groupSize: 'solo',
    districts: ['kamrup'],
    priceFrom: 5000,
    priceNote: 'negotiable',
    languages: ['assamese'],
    bio: 'Test bio',
    coverThumb: null,
    videoLinks: [],
    phone: '9876543210',
    whatsapp: '9876543210',
    unavailableDates: [],
    verified: false,
    ratingSum: 0,
    ratingCount: 0,
    hidden: false,
    photosCount: 1,
  );
}

Widget _app(FakeAdminRepository repository, {required String uid, required bool admin}) {
  return ProviderScope(
    overrides: [
      currentUserIdProvider.overrideWithValue(uid),
      adminStatusProvider.overrideWith((ref, uid) async => admin),
      adminRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const AdminScreen(),
    ),
  );
}

void main() {
  group('AdminScreen', () {
    testWidgets('non-admin sees no admin content', (WidgetTester tester) async {
      final repository = FakeAdminRepository(
        isAdminValue: false,
        artists: [_pendingArtist()],
      );

      await tester.pumpWidget(
        _app(repository, uid: 'customer789', admin: false),
      );
      await tester.pumpAndSettle();

      expect(find.text('You do not have access to the admin screen.'), findsOneWidget);
      expect(find.text('Pending verification'), findsNothing);
      expect(find.text('Test Artist'), findsNothing);
      expect(repository.setVerifiedCalls, 0);
    });

    testWidgets('admin sees pending verification and verifies an artist', (WidgetTester tester) async {
      final repository = FakeAdminRepository(
        isAdminValue: true,
        artists: [_pendingArtist()],
      );

      await tester.pumpWidget(
        _app(repository, uid: 'admin123', admin: true),
      );
      await tester.pumpAndSettle();

      expect(find.text('Test Artist'), findsOneWidget);
      expect(find.text('Verify'), findsOneWidget);
      expect(find.text('Hide'), findsOneWidget);

      await tester.tap(find.text('Verify'));
      await tester.pumpAndSettle();

      expect(repository.setVerifiedCalls, 1);
      expect(repository.verifiedUpdates, ['artist123']);
      expect(find.text('Test Artist'), findsNothing);
      expect(find.text('Action completed.'), findsOneWidget);
    });

    testWidgets('admin can unhide a hidden artist', (WidgetTester tester) async {
      final repository = FakeAdminRepository(
        isAdminValue: true,
        artists: [
          _pendingArtist().copyWith(hidden: true, verified: true),
        ],
      );

      await tester.pumpWidget(
        _app(repository, uid: 'admin123', admin: true),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Hidden artists'));
      await tester.pumpAndSettle();

      expect(find.text('Test Artist'), findsOneWidget);
      expect(find.text('Unhide'), findsOneWidget);

      await tester.tap(find.text('Unhide'));
      await tester.pumpAndSettle();

      expect(repository.setHiddenCalls, 1);
      expect(repository.hiddenUpdates, ['artist123']);
      expect(find.text('Test Artist'), findsNothing);
    });

    testWidgets('admin can view reports with artist and reason', (WidgetTester tester) async {
      final repository = FakeAdminRepository(
        isAdminValue: true,
        reports: [
          Report(
            id: 'report1',
            artistId: 'artist123',
            reporterId: 'customer789',
            reason: ReportReason.spam,
            note: 'Fake profile',
            createdAt: DateTime(2026, 12, 1),
          ),
        ],
        artistNames: const {'artist123': 'Test Artist'},
      );

      await tester.pumpWidget(
        _app(repository, uid: 'admin123', admin: true),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Reports'));
      await tester.pumpAndSettle();

      expect(find.text('Test Artist'), findsOneWidget);
      expect(find.text('Spam or misleading content'), findsOneWidget);
      expect(find.text('Fake profile'), findsOneWidget);
      expect(find.text('View profile'), findsOneWidget);
    });
  });
}