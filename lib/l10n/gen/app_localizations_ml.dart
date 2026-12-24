// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malayalam (`ml`).
class AppLocalizationsMl extends AppLocalizations {
  AppLocalizationsMl([String locale = 'ml']) : super(locale);

  @override
  String get commonCancel => 'റദ്ദാക്കുക';

  @override
  String get commonClose => 'അടയ്ക്കുക';

  @override
  String commonDaysAgo(int days) {
    return '$days ദിവസം മുമ്പ്';
  }

  @override
  String get commonHidePassword => 'പാസ്‌വേഡ് മറയ്ക്കുക';

  @override
  String get commonRequestFailed => 'അഭ്യർത്ഥന പരാജയപ്പെട്ടു';

  @override
  String get commonRetry => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get commonSave => 'സേവ് ചെയ്യുക';

  @override
  String get commonShowPassword => 'പാസ്‌വേഡ് കാണിക്കുക';

  @override
  String get commonToday => 'ഇന്ന്';

  @override
  String get commonYesterday => 'ഇന്നലെ';

  @override
  String get languageLabel => 'ഭാഷ';

  @override
  String get staleEarlier =>
      'നേരത്തെ സേവ് ചെയ്ത വിവരങ്ങളാണ് കാണിക്കുന്നത് — നിങ്ങളുടെ കണക്ഷൻ പരിശോധിക്കുക';

  @override
  String staleSince(String when) {
    return '$when-ന് സേവ് ചെയ്ത വിവരങ്ങളാണ് കാണിക്കുന്നത് — നിങ്ങളുടെ കണക്ഷൻ പരിശോധിക്കുക';
  }
}
