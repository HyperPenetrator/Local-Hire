import 'package:dhulia/core/connectivity/connectivity_service.dart';
import 'package:dhulia/core/routing/locale_controller.dart';
import 'package:dhulia/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MockConnectivity extends Mock implements Connectivity {}

class MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

class _FakeConnectivityService extends ConnectivityService {
  _FakeConnectivityService() : super(connectivity: MockConnectivity(), firestore: MockFirebaseFirestore());

  @override
  Stream<bool> get isOnline => Stream.value(true);
}

void main() {
  testWidgets('picking a language saves it and moves to Home', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          connectivityServiceProvider.overrideWithValue(_FakeConnectivityService()),
        ],
        child: const DhuliaApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('continue_button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('language_hi')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('continue_button')));
    await tester.pumpAndSettle();

    expect(prefs.getString(kLocaleCodeKey), 'hi');
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.text('ढुलिया'), findsWidgets);
  });
}