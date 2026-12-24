// Finds words written straight into a screen instead of into the messages (lib/l10n/*.arb), so a new
// screen cannot quietly be English only. It looks where people read text: Text(...), and the usual
// named arguments (label:, hintText:, tooltip: ...).
//
// A line that must keep its literal (a brand name, something that is not shown) ends with // l10n-ok
//
// Run: dart run tool/l10n_lint.dart
// Wired into .github/workflows/ci.yml, right after the token lint.

import 'dart:io';

/// A quoted string containing two letters in a row.
const _words = r'''(?:'(?:[^'\\$]|\\.|\$)*?[A-Za-z]{2}(?:[^'\\]|\\.)*'|"(?:[^"\\$]|\\.|\$)*?[A-Za-z]{2}(?:[^"\\]|\\.)*")''';

final _patterns = [
  RegExp(r'\b(?:Text|SelectableText|TextSpan)\(\s*(?:text:\s*)?' + _words),
  RegExp(
    r'\b(?:label|labelText|hintText|helperText|errorText|title|subtitle|tooltip|semanticLabel|semanticsLabel|message|headline|body|hint|actionLabel|confirmLabel|buttonLabel|emptyText|caption)\s*:\s*' +
        _words,
  ),
];

/// Names that are the same in every language.
final _allowed = RegExp(r'''^.*?['"](?:Pavio|UPI|KYC|Aadhaar|OTP|QR|PG|PDF|DigiLocker|Razorpay|WhatsApp)['"]''');

/// A string made only of values: "$a · $b", '${x}/${y}'.
bool _onlyValues(String literal) => !RegExp(r'[A-Za-z]{2}').hasMatch(
  literal.replaceAll(RegExp(r'\$\{[^}]*\}|\$\w+'), ''),
);

void main() {
  final libDir = Directory('lib');
  if (!libDir.existsSync()) {
    stderr.writeln('l10n_lint: no lib/ directory found; run from the tenant-app package root.');
    exitCode = 2;
    return;
  }
  final found = <String>[];
  for (final file in libDir.listSync(recursive: true).whereType<File>()) {
    final path = file.path;
    // The messages themselves, and the legal texts, which stay in English on purpose.
    if (!path.endsWith('.dart') || path.startsWith('lib/l10n/') || path.endsWith('legal_screens.dart')) continue;
    // The Guests screen is converted in its own pull request, stacked on the other guest screen work.
    // Remove this skip when the Guests screen is converted.
    if (path == 'lib/features/guests/guests_screen.dart') continue;
    final source = file.readAsStringSync();
    final lines = source.split('\n');
    for (final pattern in _patterns) {
      for (final match in pattern.allMatches(source)) {
        final line = '\n'.allMatches(source.substring(0, match.end)).length;
        final text = match.group(0)!;
        final literal = text.substring(text.indexOf(RegExp('''['"]''')));
        if (lines[line].contains('// l10n-ok') || _onlyValues(literal) || _allowed.hasMatch(text)) continue;
        if (lines[line].trimLeft().startsWith('//')) continue;
        found.add('$path:${line + 1}: ${lines[line].trim()}');
      }
    }
  }
  if (found.isEmpty) {
    stdout.writeln('l10n_lint: no words written straight into a screen.');
    return;
  }
  found.sort();
  stderr.writeln('l10n_lint: ${found.length} to move into lib/l10n/app_*.arb (context.l10n):');
  found.forEach(stderr.writeln);
  exitCode = 1;
}
