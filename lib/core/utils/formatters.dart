import 'package:dhulia/l10n/app_localizations.dart';

String formatEnumKey(String? rawKey, {String prefix = ''}) {
  if (rawKey == null || rawKey.isEmpty) return '';

  var text = rawKey;
  if (prefix.isNotEmpty && text.startsWith(prefix)) {
    text = text.substring(prefix.length);
  }

  // Replace underscores with spaces
  text = text.replaceAll('_', ' ');

  // Insert spaces before capital letters (camelCase conversion)
  final exp = RegExp(r'(?<=[a-z])[A-Z]');
  text = text.replaceAllMapped(exp, (match) => ' ${match.group(0)}');

  // Capitalize first letter of each word
  return text
      .split(' ')
      .map((word) {
        if (word.isEmpty) return '';
        return word[0].toUpperCase() + word.substring(1);
      })
      .join(' ');
}

String formatEventType(String? eventType, AppLocalizations l10n) {
  if (eventType == null || eventType.isEmpty) return '';
  switch (eventType) {
    case 'wedding':
      return l10n.bookingRequestEventTypeWedding;
    case 'bihu_function':
      return l10n.bookingRequestEventTypeBihu;
    case 'puja':
      return l10n.bookingRequestEventTypePuja;
    case 'college_fest':
      return l10n.bookingRequestEventTypeCollegeFest;
    case 'private_party':
      return l10n.bookingRequestEventTypePrivateParty;
    case 'other':
      return l10n.bookingRequestEventTypeOther;
    default:
      return formatEnumKey(eventType, prefix: 'bookingRequestEventType');
  }
}

String formatDistrict(String? district) {
  return formatEnumKey(district, prefix: 'districts');
}

String formatLanguage(String? language) {
  return formatEnumKey(language, prefix: 'languages');
}
