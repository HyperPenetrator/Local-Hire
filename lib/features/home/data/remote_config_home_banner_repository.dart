import 'package:firebase_remote_config/firebase_remote_config.dart';

import 'package:dhulia/features/home/domain/home_banner.dart';
import 'package:dhulia/features/home/domain/home_banner_repository.dart';

/// Firebase Remote Config implementation. Safe defaults are disabled, so an
/// offline first launch shows no banner instead of an error.
class RemoteConfigHomeBannerRepository implements HomeBannerRepository {
  static const String _enabledKey = 'dhulia_banner_enabled';
  static const String _linkKey = 'dhulia_banner_link';
  static const String _titlePrefix = 'dhulia_banner_title_';
  static const String _subtitlePrefix = 'dhulia_banner_subtitle_';

  RemoteConfigHomeBannerRepository([FirebaseRemoteConfig? remoteConfig])
      : _remoteConfig = remoteConfig ?? FirebaseRemoteConfig.instance;

  final FirebaseRemoteConfig _remoteConfig;

  @override
  Future<HomeBanner> fetchBanner({required String locale}) async {
    try {
      final enabled = _remoteConfig.getValue(_enabledKey).asBool();
      if (!enabled) return const HomeBanner.disabled();

      final title = _value(_remoteConfig, '$_titlePrefix$locale');
      final subtitle = _value(_remoteConfig, '$_subtitlePrefix$locale');
      final link = _value(_remoteConfig, _linkKey);

      if (title.trim().isEmpty) return const HomeBanner.disabled();
      return HomeBanner(
        enabled: true,
        title: title,
        subtitle: subtitle,
        link: link.isEmpty ? null : link,
      );
    } catch (_) {
      // Offline, not initialized, or fetch failed: safe default.
      return const HomeBanner.disabled();
    }
  }

  String _value(FirebaseRemoteConfig remoteConfig, String key) {
    try {
      return remoteConfig.getValue(key).asString();
    } catch (_) {
      return '';
    }
  }
}