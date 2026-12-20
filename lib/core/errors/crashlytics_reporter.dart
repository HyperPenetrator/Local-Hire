import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import 'package:dhulia/core/errors/app_error.dart';

/// Reports mapped, non-fatal failures to Crashlytics. Implementations must
/// never include personal data: only the stable [AppError.messageKey] is sent.
abstract class CrashlyticsReporter {
  void reportNonFatal(AppError error, {String? screen});
}

class FirebaseCrashlyticsReporter implements CrashlyticsReporter {
  const FirebaseCrashlyticsReporter();

  @override
  void reportNonFatal(AppError error, {String? screen}) {
    unawaited(
      FirebaseCrashlytics.instance.recordError(
        _AppErrorException(error),
        StackTrace.current,
        reason: error.messageKey,
        information: screen != null ? ['screen: $screen'] : [],
        fatal: false,
      ),
    );
  }
}

class _AppErrorException implements Exception {
  const _AppErrorException(this.error);

  final AppError error;

  @override
  String toString() => 'AppError: ${error.messageKey}';
}

class NoopCrashlyticsReporter implements CrashlyticsReporter {
  const NoopCrashlyticsReporter();

  @override
  void reportNonFatal(AppError error, {String? screen}) {}
}

/// Runs [action], reporting any mapped failure through [reporter], then
/// rethrows so the caller can show its normal error state.
Future<T> reportAppErrors<T>(
  CrashlyticsReporter reporter,
  String screen,
  Future<T> Function() action,
) async {
  try {
    return await action();
  } catch (error) {
    final appError = error is AppError ? error : mapFirebaseException(error);
    reporter.reportNonFatal(appError, screen: screen);
    rethrow;
  }
}