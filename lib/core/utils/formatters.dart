import 'package:dhulia/l10n/app_localizations.dart';

String formatEnumKey(String? rawKey, {String prefix = ''}) {
  if (rawKey == null || rawKey.isEmpty) return '';

  var text = rawKey;
  if (prefix.isNotEmpty && text.startsWith(prefix)) {
    text = text.substring(prefix.length);
  }

  // Specifically strip 'state' and 'languages' prefixes if present
  for (final p in ['state', 'languages']) {
    if (text.toLowerCase().startsWith(p.toLowerCase())) {
      text = text.substring(p.length);
      break;
    }
  }

  // Remove leading underscores or hyphens if any left
  if (text.startsWith('_') || text.startsWith('-')) {
    text = text.substring(1);
  }

  // Replace underscores and hyphens with spaces
  text = text.replaceAll('_', ' ').replaceAll('-', ' ');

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

String formatCategory(String? category, AppLocalizations l10n) {
  if (category == null || category.isEmpty) return '';
  switch (category) {
    case 'categoryBihuDancer':
    case 'categoriesBihuDancer':
      return l10n.categoryBihuDancer;
    case 'categoryDhulia':
    case 'categoriesDhulia':
      return l10n.categoryDhulia;
    case 'categoryDhol':
    case 'categoriesDhol':
      return l10n.categoryDhol;
    case 'categoryPepaPlayer':
    case 'categoriesPepaPlayer':
      return l10n.categoryPepaPlayer;
    case 'categoryGogona':
    case 'categoriesGogona':
      return l10n.categoryGogona;
    case 'categoryToka':
    case 'categoriesToka':
      return l10n.categoryToka;
    case 'categoryBihuTroupe':
    case 'categoriesBihuTroupe':
      return l10n.categoryBihuTroupe;
    case 'categoryBand':
    case 'categoriesBand':
      return l10n.categoryBand;
    case 'categoryOther':
    case 'categoriesOther':
      return l10n.categoryOther;
    default:
      if (category.startsWith('categories')) {
        return formatEnumKey(category, prefix: 'categories');
      }
      return formatEnumKey(category, prefix: 'category');
  }
}

String categoryLabel(String? key, AppLocalizations l10n) =>
    formatCategory(key, l10n);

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
