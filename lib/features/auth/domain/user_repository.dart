import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:dhulia/features/auth/domain/user_model.dart';

/// Abstract repository for the `users/{uid}` document.
abstract class UserRepository {
  /// Watches the user document for [uid].
  Stream<AppUser?> watchUser(String uid);

  /// Reads the user document for [uid] once.
  Future<AppUser?> getUser(String uid);

  /// Creates the user document for [uid]. Fails if it already exists.
  Future<void> createUser({required AppUser user});

  /// Updates only the given fields on the user document for [uid].
  Future<void> updateUser({required String uid, required Map<String, dynamic> data});
}
