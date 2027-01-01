/// Every screen's words. In a widget: `context.l10n.homeTitle`. Outside one (date and money
/// helpers, a push handler): `activeStrings`.
library;

import 'package:material_ui/material_ui.dart';

import 'app_language.dart';
import 'gen/app_localizations.dart';
import 'gen/app_localizations_en.dart';

export 'app_language.dart';
export 'gen/app_localizations.dart';

/// English, for a widget shown without the app around it (most tests).
final AppLocalizations englishStrings = AppLocalizationsEn();

/// The words of the language the app is in now, for code that has no BuildContext.
AppLocalizations get activeStrings =>
    lookupAppLocalizations(AppLanguage.instance.value);

extension L10nContext on BuildContext {
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ??
      englishStrings;
}
