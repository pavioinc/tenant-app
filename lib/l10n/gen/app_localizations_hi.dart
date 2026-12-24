// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get commonCancel => 'रद्द करें';

  @override
  String get commonClose => 'बंद करें';

  @override
  String commonDaysAgo(int days) {
    return '$days दिन पहले';
  }

  @override
  String get commonHidePassword => 'पासवर्ड छिपाएँ';

  @override
  String get commonRequestFailed => 'अनुरोध विफल रहा';

  @override
  String get commonRetry => 'फिर कोशिश करें';

  @override
  String get commonSave => 'सहेजें';

  @override
  String get commonShowPassword => 'पासवर्ड दिखाएँ';

  @override
  String get commonToday => 'आज';

  @override
  String get commonYesterday => 'कल';

  @override
  String get languageLabel => 'भाषा';

  @override
  String get staleEarlier =>
      'पहले का सहेजा हुआ डेटा दिखाया जा रहा है — अपना कनेक्शन जाँचें';

  @override
  String staleSince(String when) {
    return '$when का सहेजा हुआ डेटा दिखाया जा रहा है — अपना कनेक्शन जाँचें';
  }
}
