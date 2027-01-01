import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pavio_tenant_app/features/amenities/order_card.dart';
import 'package:pavio_tenant_app/features/amenities/service_models.dart';
import 'package:pavio_tenant_app/l10n/l10n.dart';
import 'package:pavio_tenant_app/theme/pavio_spacing.dart';
import 'package:pavio_tenant_app/theme/pavio_text_styles.dart';
import 'package:pavio_tenant_app/theme/pavio_theme.dart';
import 'package:pavio_tenant_app/widgets/pavio_fit.dart';

import '../helpers/l10n.dart';
import '../helpers/layout.dart';

// What the app's text fields say under them, on a narrow phone with the fonts it ships. A field in a
// page or a bottom sheet is as wide as the phone less its padding on both sides. Hints are in
// hints_test.dart, on the screens themselves. Also the names under a laundry order's progress bar,
// which have a quarter of a card each.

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

ServiceOrder _order(String status) => ServiceOrder(
  orderId: 'o1',
  amenityName: 'Ironing',
  status: status,
  dropOffDate: '2027-01-09',
  estimatedCount: 4,
  lines: const [],
  total: 27000,
  expectedReadyAt: null,
  collectedAt: DateTime.utc(2027, 1, 9),
  charged: false,
  canCancel: false,
  canReport: false,
  report: null,
);

Future<void> _phone(WidgetTester tester, Widget body, String code, double width, double scale) async {
  tester.view.physicalSize = Size(width, 690);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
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

    testWidgets('$code: no error under a field is cut off, also with larger text', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      final faults = <String>[];
      for (final (width, scale) in [(360.0, 1.0), (320.0, 1.0), (360.0, 1.3), (320.0, 1.3)]) {
        for (final error in _errors(l10n)) {
          await _phone(tester, TextField(controller: controller, decoration: InputDecoration(errorText: error)), code, width, scale);
          faults.addAll(textFaults(tester, find.text(error)).map((fault) => '$width x$scale $fault'));
        }
      }
      expect(faults, isEmpty);
    });

    testWidgets('$code: no name of an order step is broken', (tester) async {
      final faults = <String>[];
      for (final (width, scale) in [(360.0, 1.0), (320.0, 1.0), (360.0, 1.3), (320.0, 1.3), (360.0, 2.0), (320.0, 2.0)]) {
        for (final status in ['requested', 'received', 'ready', 'collected']) {
          final card = OrderCard(order: _order(status), now: DateTime.utc(2027, 1, 9), onCancel: null, onReport: null);
          await _phone(tester, SingleChildScrollView(child: card), code, width, scale);
          for (final name in [l10n.amenitiesStepAsked, l10n.amenitiesStepWithStaff, l10n.amenitiesStepReady, l10n.amenitiesCollected]) {
            // The state line under the bar can be the same words as a step.
            faults.addAll(textFaults(tester, find.text(name).first).map((fault) => '$width x$scale $status $fault'));
            final paragraph = tester.renderObject<RenderParagraph>(
              find.descendant(of: find.text(name).first, matching: find.byType(RichText)),
            );
            final size = paragraph.textScaler.scale(paragraph.text.style!.fontSize!);
            if (size < PavioText.caption.fontSize! * scale * PavioShrink.floor - 0.01) {
              faults.add('$width x$scale $status $name: drawn at $size');
            }
          }
        }
      }
      expect(faults, isEmpty);
    });
  }
}
