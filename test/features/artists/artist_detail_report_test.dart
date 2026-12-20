import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dhulia/core/connectivity/connectivity_service.dart';
import 'package:dhulia/features/admin/data/fake_report_repository.dart';
import 'package:dhulia/features/admin/domain/admin_repository.dart';
import 'package:dhulia/features/admin/domain/report_model.dart';
import 'package:dhulia/features/admin/presentation/admin_providers.dart'
    show reportRepositoryProvider;
import 'package:dhulia/features/artists/data/fake_artist_repository.dart';
import 'package:dhulia/features/artists/data/fake_photo_repository.dart';
import 'package:dhulia/features/artists/domain/artist_model.dart';
import 'package:dhulia/features/artists/domain/artist_repository.dart';
import 'package:dhulia/features/artists/domain/photo_repository.dart';
import 'package:dhulia/features/artists/presentation/artist_detail_screen.dart';
import 'package:dhulia/features/auth/data/fake_auth_repository.dart';
import 'package:dhulia/features/auth/data/fake_user_repository.dart';
import 'package:dhulia/features/auth/domain/user_model.dart';
import 'package:dhulia/features/auth/presentation/auth_controller.dart'
    show AuthController, AuthState, authControllerProvider, authRepositoryProvider,
        userRepositoryProvider;
import 'package:dhulia/l10n/app_localizations.dart';
import 'package:dhulia/main.dart' as app_main;

class MockSharedPreferences extends Mock implements SharedPreferences {}

class FakeConnectivityService extends ConnectivityService {
  FakeConnectivityService()
      : super(connectivity: Connectivity(), firestore: FakeFirebaseFirestore());

  @override
  Stream<bool> get isOnline => Stream.value(true);
}

class MockUser extends Mock implements User {}

class _FakeAuthController extends AuthController {
  _FakeAuthController(this.user);

  final AppUser? user;

  @override
  AuthState build() => AuthState(user: user, isLoading: false);
}

Artist _testArtist() {
  return Artist(
    id: 'artist1',
    name: 'Dhulia Troupe',
    nameLower: 'dhulia troupe',
    categories: ['categoryDhol'],
    groupSize: 'groupSize6to15',
    districts: ['kamrup', 'dibrugarh'],
    priceFrom: 8000,
    priceNote: 'per event',
    languages: ['assamese', 'hindi'],
    bio: 'A dhol group from Assam.',
    coverThumb: null,
    videoLinks: [],
    phone: '9876543210',
    whatsapp: '9876543210',
    unavailableDates: ['2026-12-25'],
    verified: true,
    ratingSum: 9,
    ratingCount: 2,
    hidden: false,
  );
}

Widget _detailWidget({
  required Artist artist,
  required ArtistRepository artistRepository,
  required PhotoRepository photoRepository,
  required ReportRepository reportRepository,
}) {
  final mockUser = MockUser();
  when(() => mockUser.uid).thenReturn('customer1');
  final appUser = AppUser(
    uid: 'customer1',
    name: 'Test Customer',
    phone: '9876543210',
    role: UserRole.customer,
    language: 'en',
    createdAt: DateTime.now(),
  );

  return MediaQuery(
    data: const MediaQueryData(textScaler: TextScaler.linear(1.0)),
    child: ProviderScope(
      overrides: [
        app_main.artistRepositoryProvider.overrideWithValue(artistRepository),
        app_main.photoRepositoryProvider.overrideWithValue(photoRepository),
        reportRepositoryProvider.overrideWithValue(reportRepository),
        app_main.sharedPreferencesProvider.overrideWithValue(MockSharedPreferences()),
        authRepositoryProvider.overrideWithValue(FakeAuthRepository(mockUser)),
        authControllerProvider.overrideWith(() => _FakeAuthController(appUser)),
        userRepositoryProvider.overrideWithValue(FakeUserRepository()..seedUser(appUser)),
        connectivityServiceProvider.overrideWithValue(FakeConnectivityService()),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ArtistDetailScreen(artistId: artist.id),
      ),
    ),
  );
}

void main() {
  group('ArtistDetailScreen report flow', () {
    testWidgets('shows the report trigger and submits a report', (WidgetTester tester) async {
      final artist = _testArtist();
      final artistRepository = FakeArtistRepository();
      await artistRepository.seedArtist(artist);
      final reportRepository = FakeReportRepository();

      await tester.pumpWidget(_detailWidget(
        artist: artist,
        artistRepository: artistRepository,
        photoRepository: FakePhotoRepository(),
        reportRepository: reportRepository,
      ));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.flag_outlined), findsOneWidget);

      await tester.tap(find.byIcon(Icons.flag_outlined));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);

      await tester.tap(find.byType(DropdownButton<ReportReason>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Spam or misleading content').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Fake profile');

      await tester.tap(find.text('Submit report'));
      await tester.pumpAndSettle();

      expect(reportRepository.created, hasLength(1));
      final report = reportRepository.created.single;
      expect(report.artistId, 'artist1');
      expect(report.reporterId, 'customer1');
      expect(report.reason, ReportReason.spam);
      expect(report.note, 'Fake profile');
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Report submitted. Thank you.'), findsOneWidget);
    });
  });
}