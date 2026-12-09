import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:dhulia/features/artists/data/fake_artist_repository.dart';
import 'package:dhulia/features/artists/domain/artist_model.dart';
import 'package:dhulia/features/artists/domain/artist_repository.dart';
import 'package:dhulia/features/artists/presentation/artist_availability_calendar.dart';
import 'package:dhulia/l10n/app_localizations.dart';
import 'package:dhulia/main.dart';

class _FakeRepository implements ArtistRepository {
  @override
  Stream<Artist?> watchArtist(String artistId) => Stream.value(_testArtist);

  @override
  Future<Artist?> getArtist(String artistId) async => _testArtist;

  @override
  Future<void> createArtist({required String artistId, required Artist artist}) async {}

  @override
  Future<void> updateArtist({required String artistId, required Map<String, dynamic> data}) async {}

  @override
  Future<void> addUnavailableDate({required String artistId, required String date}) async {}

  @override
  Future<void> removeUnavailableDate({required String artistId, required String date}) async {}

  @override
  Future<ArtistPage> getArtistsPage({
    required String? district,
    required String? namePrefix,
    required List<String> categories,
    required String? groupSize,
    required int? priceMax,
    String? startAfterCursor,
    GetOptions? options,
  }) async {
    throw UnimplementedError();
  }
}

final _testArtist = Artist(
  id: 'artist1',
  name: 'Test Artist',
  nameLower: 'test artist',
  categories: ['categoryBand'],
  groupSize: 'groupSize6to15',
  districts: ['kamrup'],
  priceFrom: 1000,
  priceNote: '',
  languages: ['assamese'],
  bio: '',
  coverThumb: null,
  videoLinks: [],
  phone: '',
  whatsapp: '',
  unavailableDates: [],
  verified: false,
  ratingSum: 0,
  ratingCount: 0,
  hidden: false,
  photosCount: 0,
);

Widget _calendarWidget() {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: ProviderScope(
      overrides: [
        artistRepositoryProvider.overrideWithValue(_FakeRepository()),
      ],
      child: ArtistAvailabilityCalendar(artistId: 'artist1'),
    ),
  );
}

void main() {
  setUp(() {
    initializeDateFormatting();
  });

  testWidgets('renders calendar and shows no unavailable dates', (tester) async {
    await tester.pumpWidget(_calendarWidget());
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.text('No unavailable dates'), findsOneWidget);
  });

  test('addUnavailableDate creates default artist if document does not exist', () async {
    final repo = FakeArtistRepository();
    const artistId = 'new_artist_id';

    // Verify document does not exist initially
    final initialArtist = await repo.getArtist(artistId);
    expect(initialArtist, isNull);

    // Add unavailable date
    await repo.addUnavailableDate(artistId: artistId, date: '2026-12-08');

    // Document should now exist and contain the date
    final createdArtist = await repo.getArtist(artistId);
    expect(createdArtist, isNotNull);
    expect(createdArtist!.unavailableDates, contains('2026-12-08'));
  });
}
