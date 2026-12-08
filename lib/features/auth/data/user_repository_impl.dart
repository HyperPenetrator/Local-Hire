import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:dhulia/features/auth/domain/user_model.dart';
import 'package:dhulia/features/auth/domain/user_repository.dart';

/// Firestore implementation of [UserRepository] for `users/{uid}`.
class FirestoreUserRepository implements UserRepository {
  FirestoreUserRepository({required FirebaseFirestore firestore})
      : _firestore = firestore;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _userRef(String uid) {
    return _firestore.collection('users').doc(uid);
  }

  @override
  Stream<AppUser?> watchUser(String uid) {
    return _userRef(uid).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;
      return AppUser.fromMap(snapshot.id, snapshot.data()!);
    });
  }

  @override
  Future<AppUser?> getUser(String uid) async {
    final snapshot = await _userRef(uid).get();
    if (!snapshot.exists) return null;
    return AppUser.fromMap(snapshot.id, snapshot.data()!);
  }

  @override
  Future<void> createUser({required AppUser user}) async {
    await _userRef(user.uid).set(user.toMap());
  }

  @override
  Future<void> updateUser({
    required String uid,
    required Map<String, dynamic> data,
  }) async {
    await _userRef(uid).set(data, SetOptions(merge: true));
  }
}
