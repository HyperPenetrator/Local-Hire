/// Remote-config home banner. The flag and copy are changed without an app
/// update; the app only reads them.
class HomeBanner {
  const HomeBanner({
    required this.enabled,
    this.title = '',
    this.subtitle = '',
    this.link,
  });

  const HomeBanner.disabled() : this(enabled: false);

  final bool enabled;
  final String title;
  final String subtitle;
  final String? link;

  bool get isVisible => enabled && title.trim().isNotEmpty;
}