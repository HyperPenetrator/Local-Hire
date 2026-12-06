import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import 'package:dhulia/features/auth/domain/auth_repository.dart';

/// In-memory implementation of [AuthRepository] for tests.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository() : _controller = StreamController<User?>();

  final StreamController<User?> _controller;
  User? _user;

  @override
  Stream<User?> get authState => _controller.stream;

  /// Simulates a Google sign-in with the given [user]. Pass `null` to sign out.
  /// Emits the value synchronously so tests can observe it immediately.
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

  void dispose() {
    _controller.close();
  }
}
