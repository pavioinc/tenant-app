// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Telugu (`te`).
class AppLocalizationsTe extends AppLocalizations {
  AppLocalizationsTe([String locale = 'te']) : super(locale);

  @override
  String get commonCancel => 'రద్దు చేయండి';

  @override
  String get commonClose => 'మూసివేయండి';

  @override
  String commonDaysAgo(int days) {
    return '$days రోజుల క్రితం';
  }

  @override
  String get commonHidePassword => 'పాస్‌వర్డ్ దాచు';

  @override
  String get commonRequestFailed => 'అభ్యర్థన విఫలమైంది';

  @override
  String get commonRetry => 'మళ్లీ ప్రయత్నించండి';

  @override
  String get commonSave => 'సేవ్ చేయండి';

  @override
  String get commonShowPassword => 'పాస్‌వర్డ్ చూపించు';

  @override
  String get commonToday => 'ఈ రోజు';

  @override
  String get commonYesterday => 'నిన్న';

  @override
  String get languageLabel => 'భాష';

  @override
  String get staleEarlier =>
      'ఇంతకు ముందు సేవ్ చేసిన సమాచారం చూపబడుతోంది — మీ కనెక్షన్‌ను తనిఖీ చేయండి';

  @override
  String staleSince(String when) {
    return '$when నాటి సేవ్ చేసిన సమాచారం చూపబడుతోంది — మీ కనెక్షన్‌ను తనిఖీ చేయండి';
  }
}
