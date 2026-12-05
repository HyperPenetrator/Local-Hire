import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:dhulia/core/connectivity/connectivity_service.dart';

class MockConnectivity extends Mock implements Connectivity {}

class MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

void main() {
  group('ConnectivityService', () {
    late MockConnectivity mockConnectivity;
    late MockFirebaseFirestore mockFirestore;
    late ConnectivityService service;

    setUp(() {
      mockConnectivity = MockConnectivity();
      mockFirestore = MockFirebaseFirestore();

      service = ConnectivityService(
        connectivity: mockConnectivity,
        firestore: mockFirestore,
        reachabilityPing: () async {},
        pingTimeout: const Duration(milliseconds: 100),
        checkInterval: const Duration(seconds: 1),
      );
    });

    test('A1: reports offline when interface is down', () async {
      when(() => mockConnectivity.checkConnectivity())
          .thenAnswer((_) async => [ConnectivityResult.none]);
      when(() => mockConnectivity.onConnectivityChanged)
          .thenAnswer((_) => Stream.value([ConnectivityResult.none]));

      final isOnline = await service.checkOnce();
      expect(isOnline, isFalse);
    });

    test('A2: reports offline when interface is up but ping fails', () async {
      final failingService = ConnectivityService(
        connectivity: mockConnectivity,
        firestore: mockFirestore,
        reachabilityPing: () => Future.error(Exception('Network error')),
        pingTimeout: const Duration(milliseconds: 100),
        checkInterval: const Duration(seconds: 1),
      );

      when(() => mockConnectivity.checkConnectivity())
          .thenAnswer((_) async => [ConnectivityResult.wifi]);
      when(() => mockConnectivity.onConnectivityChanged)
          .thenAnswer((_) => Stream.value([ConnectivityResult.wifi]));

      final isOnline = await failingService.checkOnce();
      expect(isOnline, isFalse);
    });

    test('reports online when interface is up and ping succeeds', () async {
      when(() => mockConnectivity.checkConnectivity())
          .thenAnswer((_) async => [ConnectivityResult.wifi]);

      final isOnline = await service.checkOnce();
      expect(isOnline, isTrue);
    });

    test('isOnline stream emits false when interface is down', () async {
      when(() => mockConnectivity.onConnectivityChanged)
          .thenAnswer((_) => Stream.value([ConnectivityResult.none]));

      final stream = service.isOnline;
      final result = await stream.first;
      expect(result, isFalse);
    });

    test('isOnline stream emits false when ping times out', () async {
      final slowService = ConnectivityService(
        connectivity: mockConnectivity,
        firestore: mockFirestore,
        reachabilityPing: () => Future.delayed(const Duration(seconds: 10)),
        pingTimeout: const Duration(milliseconds: 100),
        checkInterval: const Duration(seconds: 1),
      );

      when(() => mockConnectivity.onConnectivityChanged)
          .thenAnswer((_) => Stream.value([ConnectivityResult.wifi]));

      final stream = slowService.isOnline;
      final result = await stream.first.timeout(const Duration(seconds: 1));
      expect(result, isFalse);
    });
  });
}