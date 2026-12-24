import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pavio_tenant_app/features/amenities/report_dialog.dart';
import 'package:pavio_tenant_app/l10n/l10n.dart';
import 'package:pavio_tenant_app/theme/pavio_spacing.dart';
import 'package:pavio_tenant_app/theme/pavio_theme.dart';
import 'package:pavio_tenant_app/widgets/pavio_password_field.dart';

import '../helpers/l10n.dart';
import '../helpers/layout.dart';

// What the app's text fields say under them and in them, on a 360 px phone with the fonts it ships.
// A field in a page or a bottom sheet is as wide as the phone less its padding on both sides.

List<String> _errors(AppLocalizations l) => [
  l.authEnterEmailPassword,
  l.authNetworkError,
  l.authInvalidEmail,
  l.authEnterResetCode,
  l.authWeakPassword,
  l.authPasswordMismatch,
  l.authInvalidResetCode,
  l.authEnterFirstName,
  l.authEnterLastName,
  l.vehiclesEnterPlate,
  l.vehiclesAddFailed,
  l.profileNamePhoneRequired,
  l.profileContactSaveFailed,
  l.profileEnterCurrentPassword,
  l.profilePasswordTooShort,
  l.profileCurrentPasswordWrong,
  l.complaintsDescribeIssue,
  l.complaintsSubmitFailed,
];

List<String> _hints(AppLocalizations l) => [
  l.authResetCodeHint,
  l.authFirstNameExample,
  l.authLastNameExample,
  l.profileRelationshipHint,
  l.leaseFullNameHint,
];

List<String> _passwordHints(AppLocalizations l) => [
  l.authPasswordHint,
  l.authEnterPasswordHint,
  l.authNewPasswordHint,
  l.authReenterPasswordHint,
  l.profileCurrentPasswordHint,
  l.profilePasswordMinHint,
];

Future<void> _phone(WidgetTester tester, Widget body, String code) async {
  tester.view.physicalSize = const Size(360, 690);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await pumpInLanguage(
    tester,
    Theme(
      data: PavioTheme.light(),
      child: Scaffold(body: Padding(padding: const EdgeInsets.all(PavioSpacing.s24), child: body)),
    ),
    code,
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadAppFonts);

  for (final code in ['en', 'ml', 'ta', 'hi', 'te']) {
    final l10n = lookupAppLocalizations(Locale(code));

    testWidgets('$code: no error under a field is cut off', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      final faults = <String>[];
      for (final error in _errors(l10n)) {
        await _phone(tester, TextField(controller: controller, decoration: InputDecoration(errorText: error)), code);
        faults.addAll(textFaults(tester, find.text(error)));
      }
      expect(faults, isEmpty);
    });

    testWidgets('$code: no hint in a field is cut off', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      final faults = <String>[];
      for (final (hint, password) in [
        for (final hint in _hints(l10n)) (hint, false),
        for (final hint in _passwordHints(l10n)) (hint, true),
      ]) {
        await _phone(
          tester,
          password
              ? PavioPasswordField(controller: controller, hintText: hint)
              : TextField(controller: controller, decoration: InputDecoration(hintText: hint)),
          code,
        );
        faults.addAll(textFaults(tester, find.text(hint)));
      }
      expect(faults, isEmpty);
    });

    testWidgets('$code: typed words stay in the middle of a field whose hint wraps', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      for (final hint in _passwordHints(l10n)) {
        controller.clear();
        await _phone(tester, PavioPasswordField(controller: controller, hintText: hint), code);
        final height = tester.getSize(find.byType(TextField)).height;
        await tester.enterText(find.byType(TextField), 'abc');
        await tester.pumpAndSettle();
        expect(tester.getSize(find.byType(TextField)).height, height, reason: hint);
        expect(
          tester.getCenter(find.byType(EditableText)).dy,
          moreOrLessEquals(tester.getCenter(find.byType(TextField)).dy, epsilon: 1),
          reason: hint,
        );
      }
    });

    testWidgets('$code: the hint of the report dialog is whole', (tester) async {
      await _phone(
        tester,
        Builder(
          builder: (context) => TextButton(onPressed: () => askWhatIsWrong(context), child: const Icon(Icons.add)),
        ),
        code,
      );
      await tester.tap(find.byType(TextButton));
      await tester.pumpAndSettle();
      expect(textFaults(tester, find.text(l10n.amenitiesReportExample)), isEmpty);
    });
  }
}
