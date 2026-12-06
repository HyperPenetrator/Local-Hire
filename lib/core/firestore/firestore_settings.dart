import 'package:cloud_firestore/cloud_firestore.dart';

/// Configures Firestore for offline-first use.
///
/// Persistence is enabled with a 100 MB cache so previously loaded data is
/// available when the device is offline. This satisfies test A11.
Future<void> configureFirestore() async {
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: 100 * 1024 * 1024,
  );
}
