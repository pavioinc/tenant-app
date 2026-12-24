import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pavio_tenant_app/l10n/l10n.dart';

/// Shows [home] with the app in [code], the way PavioTenantApp does. The language is put back to
/// English when the test ends.
Future<void> pumpInLanguage(WidgetTester tester, Widget home, String code) async {
  AppLanguage.instance.value = Locale(code);
  addTearDown(AppLanguage.instance.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(code),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: home,
    ),
  );
}

final _latinWord = RegExp(r'[A-Za-z]{2,}');

/// Names written the same way in every language.
final _sameEverywhere = RegExp(
  r'\b(Pavio|KYC|UPI|GST|OTP|QR|PG|PDF|ID|PAN|SMS|Aadhaar|Razorpay|WhatsApp|DigiLocker|IFSC|JPG|PNG|MB|KB|Wi-Fi)\b',
);

/// Words in Latin letters on a screen that is not in English: what was never put in the messages.
/// [data] is what may stay: names, addresses and other things a person or the server wrote.
/// Scrolls nothing, so call it after each part of a long screen is brought into view.
List<String> latinLeftovers(WidgetTester tester, {List<Pattern> data = const []}) {
  final shown = <String>[];
  void add(String? text) {
    if (text != null && text.trim().isNotEmpty) shown.add(text);
  }

  for (final widget in tester.widgetList(find.byType(RichText, skipOffstage: false))) {
    add((widget as RichText).text.toPlainText(includeSemanticsLabels: false));
  }
  for (final field in tester.widgetList<TextField>(find.byType(TextField, skipOffstage: false))) {
    add(field.decoration?.hintText);
    add(field.decoration?.labelText);
    add(field.decoration?.helperText);
    add(field.decoration?.errorText);
  }
  for (final tip in tester.widgetList<Tooltip>(find.byType(Tooltip, skipOffstage: false))) {
    add(tip.message);
  }
  return [
    for (final text in shown)
      if (_latinWord.hasMatch(_strip(text, data))) text,
  ];
}

String _strip(String text, List<Pattern> data) {
  var rest = text;
  for (final pattern in data) {
    rest = rest.replaceAll(pattern, '');
  }
  return rest.replaceAll(_sameEverywhere, '');
}
