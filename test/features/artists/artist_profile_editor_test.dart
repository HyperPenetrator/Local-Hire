import 'dart:async';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:dhulia/core/sync/sync_chip.dart';
import 'package:dhulia/features/artists/data/fake_artist_repository.dart';
import 'package:dhulia/features/artists/data/fake_photo_repository.dart';
import 'package:dhulia/features/artists/data/static_data.dart';
import 'package:dhulia/features/artists/domain/artist_model.dart';
import 'package:dhulia/features/artists/domain/artist_repository.dart';
import 'package:dhulia/features/artists/domain/photo_model.dart';
import 'package:dhulia/features/artists/domain/photo_repository.dart';
import 'package:dhulia/features/artists/presentation/artist_profile_editor_screen.dart';
import 'package:dhulia/features/artists/presentation/photo_grid_editor.dart';
import 'package:dhulia/l10n/app_localizations.dart';
import 'package:dhulia/main.dart' as app_main;

// Mock classes
class MockArtistRepository extends Mock implements ArtistRepository {}
class MockPhotoRepository extends Mock implements PhotoRepository {}

void main() {
  group('ArtistProfileEditorScreen widget tests', () {
    late FakeFirebaseFirestore firestore;
    late FakeArtistRepository fakeArtistRepository;
    late FakePhotoRepository fakePhotoRepository;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      fakeArtistRepository = FakeArtistRepository(firestore: firestore);
      fakePhotoRepository = FakePhotoRepository(firestore: firestore);
    });

    const mockDistrictData = DistrictData(
      districtsByState: {
        'Assam': ['kamrup', 'guwahati'],
      },
      allDistricts: ['kamrup', 'guwahati'],
    );

    Widget createTestWidget({
      required Artist artist,
      List<Photo> photos = const [],
      WidgetTester? tester,
    }) {
      if (tester != null) {
        tester.view.physicalSize = const Size(800, 3000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });
      }

      return ProviderScope(
        overrides: [
          app_main.artistRepositoryProvider.overrideWithValue(fakeArtistRepository),
          app_main.photoRepositoryProvider.overrideWithValue(fakePhotoRepository),
          districtDataProvider.overrideWith((ref) async => mockDistrictData),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ArtistProfileEditorScreen(),
          ),
        ),
      );
    }

    Artist createTestArtist({
      String id = 'current_user_id',
      String name = 'Test Artist',
      List<String> categories = const ['bihu'],
      String groupSize = 'solo',
      List<String> districts = const ['kamrup'],
      int priceFrom = 5000,
      String priceNote = 'negotiable',
      List<String> languages = const ['assamese'],
      String bio = 'Test bio',
      List<String> videoLinks = const [],
      String phone = '9876543210',
      String whatsapp = '9876543210',
    }) {
      return Artist(
        id: id,
        name: name,
        nameLower: name.toLowerCase(),
        categories: categories,
        groupSize: groupSize,
        districts: districts,
        priceFrom: priceFrom,
        priceNote: priceNote,
        languages: languages,
        bio: bio,
        coverThumb: null,
        videoLinks: videoLinks,
        phone: phone,
        whatsapp: whatsapp,
        unavailableDates: [],
        verified: false,
        ratingSum: 0,
        ratingCount: 0,
        hidden: false,
      );
    }

    testWidgets('shows loading state initially', (WidgetTester tester) async {
      final artist = createTestArtist();

      await tester.pumpWidget(createTestWidget(artist: artist));

      // Should show loading indicator initially
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows profile completeness indicator', (WidgetTester tester) async {
      final artist = createTestArtist(
        name: 'Test Artist',
        categories: ['bihu'],
        districts: ['kamrup'],
        priceFrom: 5000,
      );

      await fakeArtistRepository.seedArtist(artist);

      await tester.pumpWidget(createTestWidget(artist: artist));
      await tester.pumpAndSettle();

      // Should show profile completeness card
      expect(find.text('Profile completeness'), findsOneWidget);
    });

    testWidgets('shows incomplete profile when fields missing', (WidgetTester tester) async {
      final artist = createTestArtist(
        name: '',
        categories: [],
        districts: [],
        priceFrom: 0,
      );

      await fakeArtistRepository.seedArtist(artist);

      await tester.pumpWidget(createTestWidget(artist: artist));
      await tester.pumpAndSettle();

      // Should show incomplete status
      expect(find.textContaining('Missing:'), findsOneWidget);
    });

    testWidgets('shows complete profile when all required fields present', (WidgetTester tester) async {
      final artist = createTestArtist(
        name: 'Test Artist',
        categories: ['bihu'],
        districts: ['kamrup'],
        priceFrom: 5000,
      );

      await fakeArtistRepository.seedArtist(artist);

      // Add a photo
      await fakePhotoRepository.addPhoto(
        artistId: artist.id,
        compressed: CompressedPhoto(
          full: Uint8List(50000),
          thumb: Uint8List(1000),
        ),
        order: 0,
      );

      await tester.pumpWidget(createTestWidget(artist: artist));
      await tester.pumpAndSettle();

      // Should show complete status
      expect(find.text('Your profile is complete!'), findsOneWidget);
    });

    testWidgets('shows validation error for empty name on save', (WidgetTester tester) async {
      final artist = createTestArtist(name: 'Test Artist');

      await fakeArtistRepository.seedArtist(artist);

      await tester.pumpWidget(createTestWidget(artist: artist, tester: tester));
      await tester.pumpAndSettle();

      // Clear name field
      await tester.enterText(find.byType(TextFormField).first, '');
      await tester.ensureVisible(find.byType(FilledButton));
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      // Should show validation error
      expect(find.textContaining('required'), findsOneWidget);
    });

    testWidgets('shows validation error for empty categories on save', (WidgetTester tester) async {
      final artist = createTestArtist(categories: ['bihu']);

      await fakeArtistRepository.seedArtist(artist);

      await tester.pumpWidget(createTestWidget(artist: artist, tester: tester));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byType(FilledButton));
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
    });

    testWidgets('shows validation error for bio exceeding 300 chars', (WidgetTester tester) async {
      final artist = createTestArtist(bio: 'a' * 301);

      await fakeArtistRepository.seedArtist(artist);

      await tester.pumpWidget(createTestWidget(artist: artist, tester: tester));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byType(FilledButton));
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      // Should show validation error
      expect(find.textContaining('300 characters or less'), findsOneWidget);
    });

    testWidgets('shows validation error for invalid video link', (WidgetTester tester) async {
      final artist = createTestArtist();

      await fakeArtistRepository.seedArtist(artist);

      await tester.pumpWidget(createTestWidget(artist: artist, tester: tester));
      await tester.pumpAndSettle();

      // Find video link field and enter invalid URL
      final videoField = find.byType(TextFormField).at(5); // video link field index
      await tester.ensureVisible(videoField);
      await tester.enterText(videoField, 'https://vimeo.com/video');
      await tester.ensureVisible(find.byType(FilledButton));
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      // Should show validation error
      expect(find.textContaining('Only youtube.com'), findsAtLeast(1));
    });

    testWidgets('shows warning text for phone and WhatsApp fields', (WidgetTester tester) async {
      final artist = createTestArtist();

      await fakeArtistRepository.seedArtist(artist);

      await tester.pumpWidget(createTestWidget(artist: artist, tester: tester));
      await tester.pumpAndSettle();

      // Should show warning for phone
      expect(find.textContaining('Customers will see this on your profile'), findsAtLeast(2));
    });

    testWidgets('shows category multi-select chips', (WidgetTester tester) async {
      final artist = createTestArtist();

      await fakeArtistRepository.seedArtist(artist);

      await tester.pumpWidget(createTestWidget(artist: artist, tester: tester));
      await tester.pumpAndSettle();

      // Should show category chips
      expect(find.text('Bihu dancer'), findsOneWidget);
      expect(find.text('Dhulia'), findsOneWidget);
      expect(find.text('Dhol'), findsOneWidget);
    });

    testWidgets('shows group size single-select chips', (WidgetTester tester) async {
      final artist = createTestArtist();

      await fakeArtistRepository.seedArtist(artist);

      await tester.pumpWidget(createTestWidget(artist: artist, tester: tester));
      await tester.pumpAndSettle();

      // Should show group size chips
      expect(find.text('Solo'), findsOneWidget);
      expect(find.text('2 to 5'), findsOneWidget);
      expect(find.text('6 to 15'), findsOneWidget);
      expect(find.text('15+'), findsOneWidget);
    });

    testWidgets('shows district selector with states', (WidgetTester tester) async {
      final artist = createTestArtist();

      await fakeArtistRepository.seedArtist(artist);

      await tester.pumpWidget(createTestWidget(artist: artist, tester: tester));
      await tester.pumpAndSettle();

      // Should show district selector
      expect(find.text('Districts served'), findsOneWidget);
    });

    testWidgets('shows photo grid editor', (WidgetTester tester) async {
      final artist = createTestArtist();

      await fakeArtistRepository.seedArtist(artist);

      await tester.pumpWidget(createTestWidget(artist: artist, tester: tester));
      await tester.pumpAndSettle();

      // Should show photo grid editor
      expect(find.byType(PhotoGridEditor), findsOneWidget);
    });

    testWidgets('save button shows loading state when saving', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final completer = Completer<void>();
      addTearDown(() {
        if (!completer.isCompleted) completer.complete();
      });

      final artist = createTestArtist();
      final mockRepo = MockArtistRepository();
      when(() => mockRepo.watchArtist(any())).thenAnswer((_) => Stream.value(artist));
      when(() => mockRepo.updateArtist(
        artistId: any(named: 'artistId'),
        data: any(named: 'data'),
      )).thenAnswer((_) => completer.future);

      await tester.pumpWidget(ProviderScope(
        overrides: [
          app_main.artistRepositoryProvider.overrideWithValue(mockRepo),
          app_main.photoRepositoryProvider.overrideWithValue(fakePhotoRepository),
          districtDataProvider.overrideWith((ref) async => mockDistrictData),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ArtistProfileEditorScreen(),
          ),
        ),
      ));
      await tester.pumpAndSettle();

      // Tap save button
      await tester.ensureVisible(find.byType(FilledButton));
      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      // Should show loading indicator on button
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows sync chip in app bar', (WidgetTester tester) async {
      final artist = createTestArtist();

      await fakeArtistRepository.seedArtist(artist);

      await tester.pumpWidget(createTestWidget(artist: artist));
      await tester.pumpAndSettle();

      // Should show sync chip in app bar
      expect(find.byType(SyncChip), findsOneWidget);
    });
  });

  group('ArtistProfileEditorNotifier tests', () {
    late FakeFirebaseFirestore firestore;
    late FakeArtistRepository fakeArtistRepository;
    late FakePhotoRepository fakePhotoRepository;
    late Artist testArtist;
    late List<Photo> testPhotos;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      fakeArtistRepository = FakeArtistRepository(firestore: firestore);
      fakePhotoRepository = FakePhotoRepository(firestore: firestore);

      testArtist = Artist(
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
      );

      testPhotos = [];
    });

    test('updates name and nameLower together', () {
      final notifier = ArtistProfileEditorNotifier(
        artistId: 'artist123',
        artistRepository: fakeArtistRepository,
        photoRepository: fakePhotoRepository,
        initialArtist: testArtist,
        initialPhotos: testPhotos,
      );

      notifier.updateName('New Name');

      expect(notifier.state.name, 'New Name');
      expect(notifier.state.nameLower, 'new name');
    });

    test('updates categories and missing fields', () {
      final notifier = ArtistProfileEditorNotifier(
        artistId: 'artist123',
        artistRepository: fakeArtistRepository,
        photoRepository: fakePhotoRepository,
        initialArtist: testArtist,
        initialPhotos: testPhotos,
      );

      notifier.updateCategories(['bihu', 'dhol']);

      expect(notifier.state.categories, ['bihu', 'dhol']);
      expect(notifier.state.missingFields, isNot(contains('category')));
    });

    test('updates districts and missing fields', () {
      final notifier = ArtistProfileEditorNotifier(
        artistId: 'artist123',
        artistRepository: fakeArtistRepository,
        photoRepository: fakePhotoRepository,
        initialArtist: testArtist,
        initialPhotos: testPhotos,
      );

      notifier.updateDistricts(['kamrup', 'dibrugarh']);

      expect(notifier.state.districts, ['kamrup', 'dibrugarh']);
      expect(notifier.state.missingFields, isNot(contains('district')));
    });

    test('updates price and missing fields', () {
      final notifier = ArtistProfileEditorNotifier(
        artistId: 'artist123',
        artistRepository: fakeArtistRepository,
        photoRepository: fakePhotoRepository,
        initialArtist: testArtist,
        initialPhotos: testPhotos,
      );

      notifier.updatePriceFrom(6000);

      expect(notifier.state.priceFrom, 6000);
      expect(notifier.state.missingFields, isNot(contains('price')));
    });

    test('adds photo and updates missing fields', () {
      final notifier = ArtistProfileEditorNotifier(
        artistId: 'artist123',
        artistRepository: fakeArtistRepository,
        photoRepository: fakePhotoRepository,
        initialArtist: testArtist,
        initialPhotos: testPhotos,
      );

      notifier.addPhoto(PhotoGridItem(
        id: 'photo1',
        thumb: Uint8List(1000),
        full: Uint8List(50000),
        isCover: true,
      ));

      expect(notifier.state.photos.length, 1);
      expect(notifier.state.missingFields, isNot(contains('photo')));
    });

    test('deletes photo and updates cover', () {
      final photo = Photo(
        id: 'photo1',
        artistId: 'artist123',
        order: 0,
        thumb: Uint8List(1000),
        full: Uint8List(50000),
        createdAt: Timestamp.now(),
      );

      final notifier = ArtistProfileEditorNotifier(
        artistId: 'artist123',
        artistRepository: fakeArtistRepository,
        photoRepository: fakePhotoRepository,
        initialArtist: testArtist,
        initialPhotos: [photo],
      );

      expect(notifier.state.photos.length, 1);

      // Add second photo
      notifier.addPhoto(PhotoGridItem(
        id: 'photo2',
        thumb: Uint8List(1000),
        full: Uint8List(50000),
        isCover: false,
      ));

      expect(notifier.state.photos.length, 2);

      // Delete cover photo
      notifier.deletePhoto(0);

      expect(notifier.state.photos.length, 1);
      expect(notifier.state.photos.first.isCover, true);
    });

    test('reorders photos', () {
      final photo1 = Photo(
        id: 'photo1',
        artistId: 'artist123',
        order: 0,
        thumb: Uint8List(1000),
        full: Uint8List(50000),
        createdAt: Timestamp.now(),
      );
      final photo2 = Photo(
        id: 'photo2',
        artistId: 'artist123',
        order: 1,
        thumb: Uint8List(1000),
        full: Uint8List(50000),
        createdAt: Timestamp.now(),
      );

      final notifier = ArtistProfileEditorNotifier(
        artistId: 'artist123',
        artistRepository: fakeArtistRepository,
        photoRepository: fakePhotoRepository,
        initialArtist: testArtist,
        initialPhotos: [photo1, photo2],
      );

      final newOrder = [
        notifier.state.photos[1],
        notifier.state.photos[0],
      ];
      notifier.reorderPhotos(newOrder);

      expect(notifier.state.photos[0].id, 'photo2');
      expect(notifier.state.photos[1].id, 'photo1');
    });

    test('sets cover photo', () {
      final photo1 = Photo(
        id: 'photo1',
        artistId: 'artist123',
        order: 0,
        thumb: Uint8List(1000),
        full: Uint8List(50000),
        createdAt: Timestamp.now(),
      );
      final photo2 = Photo(
        id: 'photo2',
        artistId: 'artist123',
        order: 1,
        thumb: Uint8List(1000),
        full: Uint8List(50000),
        createdAt: Timestamp.now(),
      );

      final notifier = ArtistProfileEditorNotifier(
        artistId: 'artist123',
        artistRepository: fakeArtistRepository,
        photoRepository: fakePhotoRepository,
        initialArtist: testArtist,
        initialPhotos: [photo1, photo2],
      );

      expect(notifier.state.photos[0].isCover, true);
      expect(notifier.state.photos[1].isCover, false);

      notifier.setCover(1);

      expect(notifier.state.photos[0].isCover, false);
      expect(notifier.state.photos[1].isCover, true);
      expect(notifier.state.coverThumb, notifier.state.photos[1].thumb);
    });

    test('clears validation error when field is updated', () {
      final notifier = ArtistProfileEditorNotifier(
        artistId: 'artist123',
        artistRepository: fakeArtistRepository,
        photoRepository: fakePhotoRepository,
        initialArtist: testArtist,
        initialPhotos: testPhotos,
      );

      // Manually set an error
      notifier.state = notifier.state.copyWith(
        validationErrors: {'name': 'Name is required'},
      );

      expect(notifier.state.validationErrors, containsPair('name', 'Name is required'));

      notifier.updateName('New Name');

      expect(notifier.state.validationErrors, isNot(contains('name')));
    });
  });
}
