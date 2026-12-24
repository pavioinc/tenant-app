import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One language the app can show: the same five as Pavio Communities.
///
/// [reviewed] says whether a person who reads the language has checked the translation. Until then
/// it is a draft: offered, marked with [draftWord], and never picked for someone automatically.
/// Set it to true only after a reviewer has signed off the whole file (see docs/TRANSLATING.md).
class AppLanguageOption {
  const AppLanguageOption(
    this.code,
    this.name, {
    this.reviewed = false,
    this.draftWord = '',
  });

  final String code;

  /// The language's own name for itself.
  final String name;
  final bool reviewed;
  final String draftWord;

  Locale get locale => Locale(code);

  /// What the picker shows.
  String get label => reviewed ? name : '$name ($draftWord)';
}

const appLanguages = [
  AppLanguageOption('en', 'English', reviewed: true),
  AppLanguageOption('ml', 'മലയാളം', draftWord: 'കരട്'),
  AppLanguageOption('ta', 'தமிழ்', draftWord: 'வரைவு'),
  AppLanguageOption('hi', 'हिन्दी', draftWord: 'मसौदा'),
  AppLanguageOption('te', 'తెలుగు', draftWord: 'ముసాయిదా'),
];

/// Which language to start in: the person's own choice if they made one (even a draft language,
/// because they chose it), else the phone's language if a reviewer has signed it off, else English.
Locale startingLocale(String? stored, List<Locale> deviceLocales) {
  for (final language in appLanguages) {
    if (language.code == stored) return language.locale;
  }
  for (final device in deviceLocales) {
    for (final language in appLanguages) {
      if (language.code == device.languageCode && language.reviewed) {
        return language.locale;
      }
    }
  }
  return const Locale('en');
}

/// The language the app is showing. It belongs to the phone, not to the account: signing out
/// keeps it, so the sign-in screen stays readable.
class AppLanguage extends ValueNotifier<Locale> {
  AppLanguage._() : super(const Locale('en'));

  static final AppLanguage instance = AppLanguage._();

  static const storageKey = 'pavio.rentals.language';

  AppLanguageOption get option =>
      appLanguages.firstWhere((l) => l.code == value.languageCode);

  /// Reads the saved choice. Call once before the first frame.
  Future<void> load() async {
    String? stored;
    try {
      stored = (await SharedPreferences.getInstance()).getString(storageKey);
    } catch (_) {
      // No storage: start from the phone's language.
    }
    value = startingLocale(stored, PlatformDispatcher.instance.locales);
  }

  Future<void> choose(Locale locale) async {
    value = locale;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(storageKey, locale.languageCode);
    } catch (_) {
      // The language still changes for this run.
    }
  }

  /// For tests: back to English without touching storage.
  @visibleForTesting
  void reset() => value = const Locale('en');
}
