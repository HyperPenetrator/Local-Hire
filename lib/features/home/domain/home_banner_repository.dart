import 'package:dhulia/features/home/domain/home_banner.dart';

/// Source of the home-screen banner. Implementations must never throw for a
/// network problem: callers rely on safe defaults.
abstract class HomeBannerRepository {
  /// Reads the banner for [locale]. Returns [HomeBanner.disabled] when the
  /// remote value is off, missing, or cannot be fetched (for example offline).
  Future<HomeBanner> fetchBanner({required String locale});
}