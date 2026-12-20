/// Build-time configuration for values that belong in the environment, not in
/// the app source. Set them with `--dart-define=NAME=value` when building, or
/// edit the defaults here for a local build.
///
/// Nothing here is a secret. The WhatsApp number and the privacy policy URL are
/// public contact/configuration values.
class AppConfig {
  const AppConfig._();

  /// WhatsApp number in international format without a leading "+", for
  /// example 919876543210. Empty means support is not configured yet.
  static const String supportWhatsAppNumber =
      String.fromEnvironment('SUPPORT_WHATSAPP_NUMBER', defaultValue: '');

  /// Public link to the privacy policy. Empty means it is not configured yet.
  static const String privacyPolicyUrl =
      String.fromEnvironment('PRIVACY_POLICY_URL', defaultValue: '');

  /// Build version shown in Settings. Keep in sync with pubspec.yaml unless
  /// APP_VERSION is passed at build time.
  static const String appVersion =
      String.fromEnvironment('APP_VERSION', defaultValue: '1.0.0+1');

  static bool get supportConfigured =>
      supportWhatsAppNumber.replaceAll(RegExp(r'[^0-9]'), '').length >= 10;

  static bool get privacyPolicyConfigured => privacyPolicyUrl.startsWith('https://');

  static String whatsappUrl({required String message}) {
    final number = supportWhatsAppNumber.replaceAll(RegExp(r'[^0-9]'), '');
    return 'https://wa.me/$number?text=${Uri.encodeComponent(message)}';
  }
}