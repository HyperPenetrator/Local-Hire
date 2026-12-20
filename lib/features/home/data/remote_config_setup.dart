import 'package:firebase_remote_config/firebase_remote_config.dart';

/// Installs safe defaults and fetches remote values once at startup.
///
/// If the network is unavailable the cached/default values remain active and
/// the app continues to run. Failures are intentionally ignored: a banner is
/// optional, and the app must not block on Remote Config.
Future<void> configureRemoteConfig() async {
  try {
    final remoteConfig = FirebaseRemoteConfig.instance;
    await remoteConfig.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 3),
        minimumFetchInterval: const Duration(minutes: 15),
      ),
    );
    await remoteConfig.setDefaults({
      'dhulia_banner_enabled': false,
      'dhulia_banner_title_as': '',
      'dhulia_banner_title_hi': '',
      'dhulia_banner_title_en': '',
      'dhulia_banner_subtitle_as': '',
      'dhulia_banner_subtitle_hi': '',
      'dhulia_banner_subtitle_en': '',
      'dhulia_banner_link': '',
    });
    await remoteConfig.fetchAndActivate();
  } catch (_) {
    // Offline or unavailable: defaults (banner off) stay active.
  }
}