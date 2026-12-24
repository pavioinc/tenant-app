// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String commonDaysAgo(int days) {
    return '$days days ago';
  }

  @override
  String get commonHidePassword => 'Hide password';

  @override
  String get commonRequestFailed => 'request failed';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonSave => 'Save';

  @override
  String get commonShowPassword => 'Show password';

  @override
  String get commonToday => 'Today';

  @override
  String get commonYesterday => 'Yesterday';

  @override
  String get languageLabel => 'Language';

  @override
  String get staleEarlier =>
      'Showing saved data from earlier — check your connection';

  @override
  String staleSince(String when) {
    return 'Showing saved data from $when — check your connection';
  }
}
