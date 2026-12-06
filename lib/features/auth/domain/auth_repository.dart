import 'package:firebase_auth/firebase_auth.dart';

/// Abstract authentication repository. Implementations may be Firebase-backed
/// (production) or a fake (tests). Never `await` writes here; UI updates
/// optimistically and listens to [authState].
abstract class AuthRepository {
  /// Emits the currently signed-in Firebase user, or `null` when signed out.
  Stream<User?> get authState;

  /// Signs in with Google. Throws an [FirebaseAuthException] on failure.
  Future<void> signInWithGoogle();

  /// Signs the current user out.
  Future<void> signOut();
}
