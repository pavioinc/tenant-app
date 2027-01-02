import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

/// What the app keeps about a resident must not go into Android's cloud backup or to
/// another phone. Nothing else fails if these settings are lost, so this reads the files.
void main() {
  const main = 'android/app/src/main';

  String read(String path) => File('$main/$path')
      .readAsStringSync()
      .replaceAll(RegExp(r'<!--.*?-->', dotAll: true), '');

  test('the manifest turns backup off and names the transfer rules', () {
    final application = RegExp(r'<application\b[^>]*>')
        .firstMatch(read('AndroidManifest.xml'))!
        .group(0)!;

    expect(application, contains('android:allowBackup="false"'));
    expect(
      application,
      contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
    );
  });

  for (final section in ['cloud-backup', 'device-transfer']) {
    test('$section takes nothing', () {
      final rules = RegExp('<$section>(.*?)</$section>', dotAll: true)
          .firstMatch(read('res/xml/data_extraction_rules.xml'))!
          .group(1)!;
      final excluded = RegExp(r'<exclude domain="(\w+)" path="\." />')
          .allMatches(rules)
          .map((match) => match.group(1))
          .toSet();

      expect(excluded, {
        'root',
        'file',
        'database',
        'sharedpref',
        'external',
        'device_root',
        'device_file',
        'device_database',
        'device_sharedpref',
      });
      expect(rules, isNot(contains('<include')));
    });
  }
}
