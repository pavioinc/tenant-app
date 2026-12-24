// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get commonCancel => 'ரத்துசெய்';

  @override
  String get commonClose => 'மூடு';

  @override
  String commonDaysAgo(int days) {
    return '$days நாட்களுக்கு முன்';
  }

  @override
  String get commonHidePassword => 'கடவுச்சொல்லை மறை';

  @override
  String get commonRequestFailed => 'கோரிக்கை தோல்வியடைந்தது';

  @override
  String get commonRetry => 'மீண்டும் முயல்';

  @override
  String get commonSave => 'சேமி';

  @override
  String get commonShowPassword => 'கடவுச்சொல்லைக் காட்டு';

  @override
  String get commonToday => 'இன்று';

  @override
  String get commonYesterday => 'நேற்று';

  @override
  String get languageLabel => 'மொழி';

  @override
  String get staleEarlier =>
      'முன்பு சேமித்த தகவல் காட்டப்படுகிறது — உங்கள் இணைப்பைச் சரிபார்க்கவும்';

  @override
  String staleSince(String when) {
    return '$when அன்று சேமித்த தகவல் காட்டப்படுகிறது — உங்கள் இணைப்பைச் சரிபார்க்கவும்';
  }
}
