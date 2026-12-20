import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:dhulia/core/routing/locale_controller.dart';
import 'package:dhulia/features/home/data/remote_config_home_banner_repository.dart';
import 'package:dhulia/features/home/domain/home_banner.dart';
import 'package:dhulia/features/home/domain/home_banner_repository.dart';

final homeBannerRepositoryProvider =
    Provider<HomeBannerRepository>((ref) => RemoteConfigHomeBannerRepository());

/// Banner state for the home screen. Safe defaults: disabled when the remote
/// value is off, the copy is missing, or the fetch fails (for example offline).
final homeBannerProvider = FutureProvider<HomeBanner>((ref) async {
  final locale =
      ref.watch(localeControllerProvider).locale?.languageCode ?? 'en';
  return ref.watch(homeBannerRepositoryProvider).fetchBanner(locale: locale);
});