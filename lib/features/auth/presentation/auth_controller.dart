import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:dhulia/core/routing/locale_controller.dart';
import 'package:dhulia/features/auth/data/auth_repository_impl.dart';
import 'package:dhulia/features/auth/data/user_repository_impl.dart';
import 'package:dhulia/features/auth/domain/auth_repository.dart';
import 'package:dhulia/features/auth/domain/user_model.dart';
import 'package:dhulia/features/auth/domain/user_repository.dart';

class AuthState {
  const AuthState({this.user, this.isLoading = true});

  final AppUser? user;
  final bool isLoading;

  bool get isSignedIn => user != null;
  bool get hasRole => user?.hasRole ?? false;

  AuthState copyWith({AppUser? user, bool? isLoading}) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class AuthController extends Notifier<AuthState> {
  late final StreamSubscription<User?> _subscription;

  AuthRepository get _authRepo => ref.read(authRepositoryProvider);
  UserRepository get _userRepo => ref.read(userRepositoryProvider);

  @override
  AuthState build() {
    AuthRepository repo;
    try {
      repo = ref.read(authRepositoryProvider);
    } catch (_) {
      // Firebase is not available (for example in tests without
      // Firebase.initializeApp()). Stay "loading" so the router does not
      // redirect away from the locale flow.
      return const AuthState(isLoading: true);
    }
    try {
      _subscription = repo.authState.listen(_onAuthChanged, onError: (_) {
        state = const AuthState(user: null, isLoading: false);
      });
      ref.onDispose(() => _subscription.cancel());
    } catch (_) {
      return const AuthState(isLoading: true);
    }
    return const AuthState(isLoading: true);
  }

  Future<void> _onAuthChanged(User? firebaseUser) async {
    if (firebaseUser == null) {
      state = const AuthState(user: null, isLoading: false);
      return;
    }
    try {
      final existing = await _userRepo.getUser(firebaseUser.uid);
      if (existing == null) {
        final language = ref.read(localeControllerProvider).locale?.languageCode ?? 'en';
        final created = AppUser(
          uid: firebaseUser.uid,
          name: firebaseUser.displayName ?? '',
          phone: '',
          role: null,
          language: language,
          createdAt: DateTime.now(),
          fcmToken: null,
        );
        await _userRepo.createUser(user: created);
        state = AuthState(user: created, isLoading: false);
      } else {
        state = AuthState(user: existing, isLoading: false);
      }
    } catch (e) {
      state = const AuthState(user: null, isLoading: false);
    }
  }

  Future<void> signInWithGoogle() async {
    await _authRepo.signInWithGoogle();
  }

  Future<void> signOut() async {
    await _authRepo.signOut();
    state = const AuthState(user: null, isLoading: false);
  }

  Future<void> updateRole(UserRole role) async {
    final user = state.user;
    if (user == null) {
      return;
    }
    await _userRepo.updateUser(uid: user.uid, data: {'role': role.value});
    state = state.copyWith(user: user.copyWith(role: role));
  }

  Future<void> updatePhone(String phone) async {
    final user = state.user;
    if (user == null) return;
    await _userRepo.updateUser(uid: user.uid, data: {'phone': phone});
    state = state.copyWith(user: user.copyWith(phone: phone));
  }
}

final authRepositoryProvider =
    Provider<AuthRepository>((ref) => FirebaseAuthRepository(
          auth: FirebaseAuth.instance,
          googleSignIn: GoogleSignIn(),
        ));

final userRepositoryProvider =
    Provider<UserRepository>((ref) => FirestoreUserRepository(
          firestore: FirebaseFirestore.instance,
        ));

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
