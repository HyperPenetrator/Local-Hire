import 'package:cloud_firestore/cloud_firestore.dart';

enum SyncState {
  pendingSync,
  syncing,
  failed,
  synced,
}

SyncState syncStateFromSnapshot(Object? snapshot) {
  if (snapshot is DocumentSnapshot) {
    return _syncStateFromMetadata(
      hasPendingWrites: snapshot.metadata.hasPendingWrites,
      isFromCache: snapshot.metadata.isFromCache,
    );
  }
  if (snapshot is QuerySnapshot) {
    return _syncStateFromMetadata(
      hasPendingWrites: snapshot.metadata.hasPendingWrites,
      isFromCache: snapshot.metadata.isFromCache,
    );
  }
  return SyncState.synced;
}

SyncState _syncStateFromMetadata({
  required bool hasPendingWrites,
  required bool isFromCache,
}) {
  if (hasPendingWrites) {
    return SyncState.pendingSync;
  }
  if (isFromCache) {
    return SyncState.synced;
  }
  return SyncState.synced;
}