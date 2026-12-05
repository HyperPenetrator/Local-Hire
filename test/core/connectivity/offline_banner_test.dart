import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:dhulia/core/connectivity/connectivity_service.dart';
import 'package:dhulia/core/connectivity/offline_banner.dart';
import 'package:dhulia/l10n/app_localizations.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MockConnectivity extends Mock implements Connectivity {}

class MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

class _TestConnectivityService extends ConnectivityService {
  final StreamController<bool> _controller = StreamController<bool>.broadcast();

  _TestConnectivityService() : super(connectivity: MockConnectivity(), firestore: MockFirebaseFirestore());

  @override
  Stream<bool> get isOnline => _controller.stream;

  void setOnline(bool value) => _controller.add(value);

  @override
  void stopPeriodicCheck() {
    _controller.close();
    super.stopPeriodicCheck();
  }
}

const Duration _testOfflineDelay = Duration(milliseconds: 100);
const Duration _testBackOnlineDelay = Duration(milliseconds: 100);

void main() {
  group('OfflineBanner', () {
    late _TestConnectivityService service;

    setUp(() {
      service = _TestConnectivityService();
    });

    tearDown(() {
      service.stopPeriodicCheck();
    });

    Widget createTestWidget({required bool initialOnline}) {
      service.setOnline(initialOnline);
      return ProviderScope(
        overrides: [
          connectivityServiceProvider.overrideWithValue(service),
        ],
        child: MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: OfflineBanner(
            offlineDelay: _testOfflineDelay,
            backOnlineDelay: _testBackOnlineDelay,
            child: const Text('Content'),
          ),
        ),
      );
    }

    testWidgets('B1: banner appears after offline delay', (tester) async {
      await tester.pumpWidget(createTestWidget(initialOnline: true));
      await tester.pump();

      expect(find.text('Content'), findsOneWidget);
      expect(find.text('Offline. Your changes will be sent when you reconnect.'), findsNothing);

      service.setOnline(false);
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Offline. Your changes will be sent when you reconnect.'), findsNothing);

      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Offline. Your changes will be sent when you reconnect.'), findsOneWidget);
    });

    testWidgets('B1: banner hides on reconnect and shows back online message', (tester) async {
      await tester.pumpWidget(createTestWidget(initialOnline: true));
      await tester.pump();

      service.setOnline(false);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Offline. Your changes will be sent when you reconnect.'), findsOneWidget);

      service.setOnline(true);
      await tester.pump();
      await tester.pump();

      expect(find.text('Offline. Your changes will be sent when you reconnect.'), findsNothing);
      expect(find.text('Back online. Syncing…'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Back online. Syncing…'), findsNothing);
    });

    testWidgets('B1: banner does not appear if offline for less than delay', (tester) async {
      await tester.pumpWidget(createTestWidget(initialOnline: true));
      await tester.pump();

      service.setOnline(false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      service.setOnline(true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Offline. Your changes will be sent when you reconnect.'), findsNothing);
      expect(find.text('Back online. Syncing…'), findsNothing);
    });
  });
}