import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dhulia/main.dart' as app_main;

const String kLocaleCodeKey = 'locale_code';

class LocaleState {
  const LocaleState({required this.locale, required this.hasChosenLanguage});

  final Locale? locale;
  final bool hasChosenLanguage;

  LocaleState copyWith({Locale? locale, bool? hasChosenLanguage}) {
    return LocaleState(
      locale: locale ?? this.locale,
      hasChosenLanguage: hasChosenLanguage ?? this.hasChosenLanguage,
    );
  }
}

class LocaleController extends Notifier<LocaleState> {
  @override
  LocaleState build() {
    final prefs = ref.watch(app_main.sharedPreferencesProvider);
    final code = prefs.getString(kLocaleCodeKey);
    if (code == null || code.isEmpty) {
      return const LocaleState(locale: Locale('en'), hasChosenLanguage: false);
    }
    return LocaleState(locale: Locale(code), hasChosenLanguage: true);
  }

  Future<void> setLocale(Locale locale) async {
    final prefs = ref.read(app_main.sharedPreferencesProvider);
    await prefs.setString(kLocaleCodeKey, locale.languageCode);
    state = LocaleState(locale: locale, hasChosenLanguage: true);
  }
}

final localeControllerProvider =
    NotifierProvider<LocaleController, LocaleState>(LocaleController.new);
