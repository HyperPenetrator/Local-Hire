import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dhulia/features/artists/domain/artist_model.dart';
import 'package:dhulia/features/artists/presentation/artist_card.dart';
import 'package:dhulia/l10n/app_localizations.dart';

Artist _testArtist({
  String id = 'a1',
  String name = 'Dhulia Troupe',
  bool verified = false,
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
    final artist = _testArtist();
    await tester.pumpWidget(_cardWidget(artist));
    await tester.pumpAndSettle();

    expect(find.text('Dhulia Troupe'), findsOneWidget);
    expect(find.textContaining('Dhol'), findsOneWidget);
    expect(find.textContaining('Kamrup'), findsOneWidget);
    expect(find.text('Rs. 5000'), findsOneWidget);
    expect(find.text('4.5 (2 reviews)'), findsOneWidget);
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
