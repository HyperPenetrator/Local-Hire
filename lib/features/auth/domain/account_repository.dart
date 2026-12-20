abstract class AccountRepository {
  /// Deletes every Firestore document owned by [uid] and anonymises the
  /// personal fields on bookings and reviews that involve [uid]. It never
  /// deletes the Firebase Auth user; the caller does that after this succeeds.
  Future<void> deleteAccountData(String uid);
}