import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dhulia/core/errors/app_error.dart';
import 'package:dhulia/l10n/app_localizations.dart';

void main() {
  group('AppError', () {
    late AppLocalizations l10n;

    setUpAll(() async {
      l10n = await AppLocalizations.delegate.load(const Locale('en'));
    });

    test('B8: resource-exhausted shows "Busy right now, please try again later."', () {
      final error = mapFirebaseException(FirebaseException(
        plugin: 'cloud_firestore',
        code: 'resource-exhausted',
        message: 'Quota exceeded',
      ));

      expect(error, isA<ResourceExhaustedError>());
      expect(error.localizedMessage(l10n), 'Busy right now, please try again later.');
    });

    test('unavailable maps to NetworkError', () {
      final error = mapFirebaseException(FirebaseException(
        plugin: 'cloud_firestore',
        code: 'unavailable',
        message: 'Service unavailable',
      ));

      expect(error, isA<NetworkError>());
      expect(error.localizedMessage(l10n), 'Network error. Please check your connection.');
    });

    test('permission-denied maps to PermissionDeniedError', () {
      final error = mapFirebaseException(FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
        message: 'Permission denied',
      ));

      expect(error, isA<PermissionDeniedError>());
      expect(error.localizedMessage(l10n), 'Permission denied.');
    });

    test('not-found maps to NotFoundError', () {
      final error = mapFirebaseException(FirebaseException(
        plugin: 'cloud_firestore',
        code: 'not-found',
        message: 'Not found',
      ));

      expect(error, isA<NotFoundError>());
      expect(error.localizedMessage(l10n), 'Not found.');
    });

    test('deadline-exceeded maps to NetworkError', () {
      final error = mapFirebaseException(FirebaseException(
        plugin: 'cloud_firestore',
        code: 'deadline-exceeded',
        message: 'Deadline exceeded',
      ));

      expect(error, isA<NetworkError>());
      expect(error.localizedMessage(l10n), 'Network error. Please check your connection.');
    });

    test('cancelled maps to NetworkError', () {
      final error = mapFirebaseException(FirebaseException(
        plugin: 'cloud_firestore',
        code: 'cancelled',
        message: 'Cancelled',
      ));

      expect(error, isA<NetworkError>());
      expect(error.localizedMessage(l10n), 'Network error. Please check your connection.');
    });

    test('unknown code maps to UnknownError', () {
      final error = mapFirebaseException(FirebaseException(
        plugin: 'cloud_firestore',
        code: 'unknown-code',
        message: 'Unknown',
      ));

      expect(error, isA<UnknownError>());
      expect(error.localizedMessage(l10n), 'Something went wrong. Please try again.');
    });

    test('FirebaseAuth network-request-failed maps to NetworkError', () {
      final error = mapFirebaseException(FirebaseAuthException(
        code: 'network-request-failed',
        message: 'Network error',
      ));

      expect(error, isA<NetworkError>());
      expect(error.localizedMessage(l10n), 'Network error. Please check your connection.');
    });

    test('FirebaseAuth too-many-requests maps to ResourceExhaustedError', () {
      final error = mapFirebaseException(FirebaseAuthException(
        code: 'too-many-requests',
        message: 'Too many requests',
      ));

      expect(error, isA<ResourceExhaustedError>());
      expect(error.localizedMessage(l10n), 'Busy right now, please try again later.');
    });

    test('FirebaseAuth user-not-found maps to NotFoundError', () {
      final error = mapFirebaseException(FirebaseAuthException(
        code: 'user-not-found',
        message: 'User not found',
      ));

      expect(error, isA<NotFoundError>());
      expect(error.localizedMessage(l10n), 'Not found.');
    });

    test('FirebaseAuth permission-denied maps to PermissionDeniedError', () {
      final error = mapFirebaseException(FirebaseAuthException(
        code: 'permission-denied',
        message: 'Permission denied',
      ));

      expect(error, isA<PermissionDeniedError>());
      expect(error.localizedMessage(l10n), 'Permission denied.');
    });

    test('non-Firebase exception maps to UnknownError', () {
      final error = mapFirebaseException(Exception('Some error'));

      expect(error, isA<UnknownError>());
      expect(error.localizedMessage(l10n), 'Something went wrong. Please try again.');
    });
  });
}