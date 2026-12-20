import 'package:firebase_auth/firebase_auth.dart';

import 'package:dhulia/core/errors/app_error.dart';
import 'package:dhulia/features/auth/domain/account_repository.dart';
import 'package:dhulia/features/auth/domain/auth_repository.dart';

/// Deletes a user's data and then the Auth account.
///
/// Order matters: Firestore data is removed/anonymised first, so a failure
/// during Auth deletion still leaves a consistent, retryable state. The
/// recent-login requirement is handled by re-authenticating with Google once
/// and retrying the Auth deletion.
// ignore_for_file: prefer_initializing_formals

class AccountDeletionService {
  AccountDeletionService({
    required AuthRepository auth,
    required AccountRepository data,
  })  : _auth = auth,
        _data = data;

  final AuthRepository _auth;
  final AccountRepository _data;

  Future<void> deleteAccount() async {
    final uid = _auth.currentUserId;
    if (uid == null) throw const NotFoundError();

    await _data.deleteAccountData(uid);

    try {
      await _auth.deleteUser();
    } on FirebaseAuthException catch (error) {
      if (error.code != 'requires-recent-login') rethrow;
      await _auth.reauthenticateWithGoogle();
      await _auth.deleteUser();
    }
  }
}