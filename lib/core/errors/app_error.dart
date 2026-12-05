import 'package:firebase_auth/firebase_auth.dart';

import 'package:dhulia/l10n/app_localizations.dart';

abstract class AppError implements Exception {
  const AppError(this.messageKey);

  final String messageKey;
}

class NetworkError extends AppError {
  const NetworkError() : super('errorNetwork');
}

class PermissionDeniedError extends AppError {
  const PermissionDeniedError() : super('errorPermissionDenied');
}

class ResourceExhaustedError extends AppError {
  const ResourceExhaustedError() : super('errorResourceExhausted');
}

class NotFoundError extends AppError {
  const NotFoundError() : super('errorNotFound');
}

class UnknownError extends AppError {
  const UnknownError() : super('errorUnknown');
}

AppError mapFirebaseException(Object error) {
  if (error is FirebaseAuthException) {
    return _mapFirebaseAuthExceptionCode(error.code);
  }
  if (error is FirebaseException) {
    return _mapFirebaseExceptionCode(error.code);
  }
  return const UnknownError();
}

AppError _mapFirebaseExceptionCode(String code) {
  return switch (code) {
    'unavailable' => const NetworkError(),
    'permission-denied' => const PermissionDeniedError(),
    'resource-exhausted' => const ResourceExhaustedError(),
    'not-found' => const NotFoundError(),
    'deadline-exceeded' => const NetworkError(),
    'cancelled' => const NetworkError(),
    _ => const UnknownError(),
  };
}

AppError _mapFirebaseAuthExceptionCode(String code) {
  return switch (code) {
    'network-request-failed' => const NetworkError(),
    'too-many-requests' => const ResourceExhaustedError(),
    'user-not-found' => const NotFoundError(),
    'permission-denied' => const PermissionDeniedError(),
    _ => const UnknownError(),
  };
}

extension AppErrorLocalization on AppError {
  String localizedMessage(AppLocalizations l10n) {
    return switch (messageKey) {
      'errorNetwork' => l10n.errorNetwork,
      'errorPermissionDenied' => l10n.errorPermissionDenied,
      'errorResourceExhausted' => l10n.errorResourceExhausted,
      'errorNotFound' => l10n.errorNotFound,
      'errorUnknown' => l10n.errorUnknown,
      _ => l10n.errorUnknown,
    };
  }
}