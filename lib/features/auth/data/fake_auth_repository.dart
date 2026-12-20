import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import 'package:dhulia/features/auth/domain/auth_repository.dart';

/// In-memory implementation of [AuthRepository] for tests.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository([User? initialUser]) : _user = initialUser, _controller = StreamController<User?>.broadcast();

  final StreamController<User?> _controller;
  User? _user;

  @override
  Stream<User?> get authState async* {
    yield _user;
    yield* _controller.stream;
  }

  @override
  String? get currentUserId => _user?.uid;

  /// Simulates a Google sign-in with the given [user]. Pass `null` to sign out.
  void setUser(User? user) {
    _user = user;
    _controller.add(user);
  }

  @override
  Future<void> signInWithGoogle() async {
    // No-op by default. Tests can call [setUser] to simulate a signed-in state.
    return;
  }

  @override
  Future<void> signOut() async {
    setUser(null);
  }

  @override
  Future<void> deleteUser() async {
    setUser(null);
  }

  @override
  Future<void> reauthenticateWithGoogle() async {
    // The fake user stays signed in; tests use this to verify the retry path.
  }

  void dispose() {
    _controller.close();
  }
}
