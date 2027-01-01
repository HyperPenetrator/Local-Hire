import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:dhulia/core/routing/locale_controller.dart';
import 'package:dhulia/features/artists/domain/artist_model.dart';
import 'package:dhulia/features/auth/data/auth_repository_impl.dart';
import 'package:dhulia/features/auth/data/account_deletion_service.dart';
import 'package:dhulia/features/auth/data/firestore_account_repository.dart';
import 'package:dhulia/features/auth/data/user_repository_impl.dart';
import 'package:dhulia/features/auth/domain/account_repository.dart';
import 'package:dhulia/features/auth/domain/auth_repository.dart';
import 'package:dhulia/features/auth/domain/user_model.dart';
import 'package:dhulia/features/auth/domain/user_repository.dart';
import 'package:dhulia/main.dart' as main;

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
      AppUser? existing;
      try {
        existing = await _userRepo.getUser(firebaseUser.uid);
      } catch (_) {
        try {
          final snapshot = await FirebaseFirestore.instance
              .collection('users')
              .doc(firebaseUser.uid)
              .get(const GetOptions(source: Source.cache));
          if (snapshot.exists) {
            existing = AppUser.fromMap(snapshot.id, snapshot.data()!);
          }
        } catch (_) {}
      }

      if (existing == null) {
        if (state.user != null && state.user!.uid == firebaseUser.uid && state.user!.hasRole) {
          state = AuthState(user: state.user, isLoading: false);
          return;
        }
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
        try {
          await _userRepo.createUser(user: created);
        } catch (_) {}
        state = AuthState(user: created, isLoading: false);
      } else {
        if (existing.role == UserRole.artist) {
          unawaited(_ensureArtistDocExists(existing.uid, existing.name));
        }
        state = AuthState(user: existing, isLoading: false);
      }
    } catch (e) {
      if (state.user != null && state.user!.uid == firebaseUser.uid) {
        state = AuthState(user: state.user, isLoading: false);
        return;
      }
      final language = ref.read(localeControllerProvider).locale?.languageCode ?? 'en';
      final fallback = AppUser(
        uid: firebaseUser.uid,
        name: firebaseUser.displayName ?? '',
        phone: '',
        role: UserRole.customer,
        language: language,
        createdAt: DateTime.now(),
        fcmToken: null,
      );
      state = AuthState(user: fallback, isLoading: false);
    }
  }

  Future<void> signInWithGoogle() async {
    await _authRepo.signInWithGoogle();
  }

  Future<void> signOut() async {
    await _authRepo.signOut();
    state = const AuthState(user: null, isLoading: false);
  }

  Future<void> _ensureArtistDocExists(String uid, String rawName) async {
    try {
      final artistRepo = ref.read(main.artistRepositoryProvider);
      final existing = await artistRepo.getArtist(uid);
      if (existing == null) {
        final name = rawName.trim().isNotEmpty ? rawName.trim() : 'Artist';
        final defaultArtist = Artist(
          id: uid,
          name: name,
          nameLower: name.toLowerCase(),
          categories: const ['categoriesBihuTroupe'],
          groupSize: 'groupSizeSolo',
          districts: const ['districtsKamrupMetropolitan'],
          priceFrom: 1000,
          priceNote: '',
          languages: const ['languagesAssamese'],
        bio: '',
        videoLinks: const [],
        phone: '',
        whatsapp: '',
        unavailableDates: const [],
        verified: false,
        ratingSum: 0,
        ratingCount: 0,
        hidden: false,
        );
        await artistRepo.createArtist(artistId: uid, artist: defaultArtist);
      }
    } catch (_) {}
  }

  Future<void> updateRole(UserRole role) async {
    final user = state.user;
    if (user == null) return;
    try {
      await _userRepo.updateUser(uid: user.uid, data: {'role': role.value});
      if (role == UserRole.artist) {
        await _ensureArtistDocExists(user.uid, user.name);
      }
    } catch (_) {}
    state = state.copyWith(user: user.copyWith(role: role));
  }

  Future<void> updateNameAndRole(String name, UserRole role) async {
    final user = state.user;
    if (user == null) return;
    try {
      await _userRepo.updateUser(
        uid: user.uid,
        data: {'name': name, 'role': role.value},
      );
      if (role == UserRole.artist) {
        await _ensureArtistDocExists(user.uid, name);
      }
    } catch (_) {}
    state = state.copyWith(user: user.copyWith(name: name, role: role));
  }

  Future<void> updatePhone(String phone) async {
    final user = state.user;
    if (user == null) return;
    try {
      await _userRepo.updateUser(uid: user.uid, data: {'phone': phone});
    } catch (_) {}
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

final accountRepositoryProvider =
    Provider<AccountRepository>((ref) => FirestoreAccountRepository(
          firestore: FirebaseFirestore.instance,
        ));

final accountDeletionServiceProvider = Provider<AccountDeletionService>((ref) {
  return AccountDeletionService(
    auth: ref.read(authRepositoryProvider),
    data: ref.read(accountRepositoryProvider),
  );
});

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);

final userProfileProvider = StreamProvider.family<AppUser?, String>((ref, uid) {
  if (uid.isEmpty) return Stream.value(null);
  final repo = ref.watch(userRepositoryProvider);
  return repo.watchUser(uid);
});
