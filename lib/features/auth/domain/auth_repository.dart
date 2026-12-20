import 'package:firebase_auth/firebase_auth.dart';

/// Thrown when Firebase Auth requires a recent sign-in before it will delete
/// the account. The UI should ask the user to sign in again and retry.
class RequiresRecentLoginException implements Exception {
  const RequiresRecentLoginException();

  @override
  String toString() => 'RequiresRecentLoginException';
}

abstract class AuthRepository {
  /// Emits the currently signed-in Firebase user, or `null` when signed out.
  Stream<User?> get authState;

  /// The UID of the current user, or `null` when signed out.
  String? get currentUserId;

  /// Signs in with Google. Throws an [FirebaseAuthException] on failure.
  Future<void> signInWithGoogle();

  /// Signs the current user out.
  Future<void> signOut();

  /// Deletes the Firebase Auth user. May require a recent sign-in.
  Future<void> deleteUser();

  /// Re-authenticates with Google so a pending account deletion is allowed.
  Future<void> reauthenticateWithGoogle();
}