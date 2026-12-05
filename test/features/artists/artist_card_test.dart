import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dhulia/features/artists/domain/artist_model.dart';
import 'package:dhulia/features/artists/presentation/artist_card.dart';
import 'package:dhulia/l10n/app_localizations.dart';

// A valid 1x1 transparent PNG (canonical minimal PNG).
final _validPng = Uint8List.fromList([
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
  0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06, 0x00, 0x00, 0x00,
  0x1F, 0x15, 0xC4, 0x89,
  0x00, 0x00, 0x00, 0x0C, 0x49, 0x44, 0x41, 0x54,
  0x08, 0xD7, 0x63, 0xF8, 0x0F, 0x00, 0x01, 0x01, 0x00, 0x01, 0x0A, 0x0B,
  0x84, 0x5D,
  0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

Artist _testArtist({
  String id = 'a1',
  String name = 'Dhulia Troupe',
  bool verified = false,
  Uint8List? coverThumb,
  int ratingSum = 9,
  int ratingCount = 2,
}) {
  return Artist(
    id: id,
    name: name,
    nameLower: name.toLowerCase(),
    categories: ['categoryDhol'],
    groupSize: 'groupSize6to15',
    districts: ['kamrup'],
    priceFrom: 5000,
    priceNote: 'per event',
    languages: ['assamese'],
    bio: 'A dhol group.',
    coverThumb: coverThumb,
    videoLinks: [],
    phone: '9876543210',
    whatsapp: '9876543210',
    unavailableDates: [],
    verified: verified,
    ratingSum: ratingSum,
    ratingCount: ratingCount,
    hidden: false,
  );
}

Widget _cardWidget(Artist artist) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: ArtistCard(artist: artist)),
  );
}

void main() {
  testWidgets('renders card fields from the artist document only', (tester) async {
    final artist = _testArtist(coverThumb: _validPng);
    await tester.pumpWidget(_cardWidget(artist));
    await tester.pumpAndSettle();

    expect(find.text('Dhulia Troupe'), findsOneWidget);
    expect(find.textContaining('Dhol'), findsOneWidget);
    expect(find.textContaining('kamrup'), findsOneWidget);
    expect(find.text('Rs. 5000'), findsOneWidget);
    expect(find.text('4.5 (2 reviews)'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Verified'), findsNothing);
  });

  testWidgets('shows verified badge when verified', (tester) async {
    final artist = _testArtist(verified: true);
    await tester.pumpWidget(_cardWidget(artist));
    await tester.pumpAndSettle();

    expect(find.text('Verified'), findsOneWidget);
  });

  testWidgets('omits rating when there are no reviews', (tester) async {
    final artist = _testArtist(ratingSum: 0, ratingCount: 0);
    await tester.pumpWidget(_cardWidget(artist));
    await tester.pumpAndSettle();

    expect(find.textContaining('reviews'), findsNothing);
    expect(find.text('Rs. 5000'), findsOneWidget);
  });

  testWidgets('shows category placeholder icon when there is no photo', (tester) async {
    final artist = _testArtist();
    await tester.pumpWidget(_cardWidget(artist));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.music_note), findsOneWidget);
  });
}
