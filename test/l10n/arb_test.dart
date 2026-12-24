import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:pavio_tenant_app/l10n/app_language.dart';

Map<String, String> _messages(String code) {
  final arb = jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync()) as Map<String, dynamic>;
  return {
    for (final entry in arb.entries)
      if (!entry.key.startsWith('@')) entry.key: entry.value as String,
  };
}

/// The names a message needs filled in: `{name}`, and the value a plural or select is chosen by.
Set<String> _placeholders(String message) => {
  for (final match in RegExp(r'\{(\w+)\s*(?:\}|,\s*(?:plural|select))').allMatches(message))
    // A lone word in braces inside a plural branch is that branch's own text.
    if (!RegExp(r'(=\d+|zero|one|two|few|many|other)\s*$').hasMatch(message.substring(0, match.start))) match.group(1)!,
};

const _scripts = {'ml': (0x0D00, 0x0D7F), 'ta': (0x0B80, 0x0BFF), 'hi': (0x0900, 0x097F), 'te': (0x0C00, 0x0C7F)};

/// Names written the same way in every language: a message of only these need not be translated.
final _sameEverywhere = RegExp(r'\b(Pavio|KYC|UPI|GST|OTP|QR|PG|PDF|ID|PAN|SMS|Aadhaar|Razorpay|WhatsApp|DigiLocker|IFSC|JPG|PNG|MB|KB|Wi-Fi)\b');

bool _hasWords(String message) =>
    RegExp(r'\p{L}{2}', unicode: true).hasMatch(message.replaceAll(RegExp(r'\{\w+\}'), '').replaceAll(_sameEverywhere, ''));

void main() {
  final en = _messages('en');
  final others = {for (final code in _scripts.keys) code: _messages(code)};

  test('the languages are the same five as Pavio Communities, English first', () {
    expect([for (final l in appLanguages) l.code], ['en', 'ml', 'ta', 'hi', 'te']);
    for (final l in appLanguages.where((l) => !l.reviewed)) {
      expect(l.draftWord, isNotEmpty, reason: l.code);
    }
  });

  test('a draft language is never picked just because the phone asks for it', () {
    expect(startingLocale(null, const [Locale('ml', 'IN')]), const Locale('en'));
    expect(startingLocale('ta', const [Locale('en')]), const Locale('ta'));
    expect(startingLocale('klingon', const []), const Locale('en'));
  });

  test('no message is empty, and no language has one English lacks', () {
    for (final MapEntry(key: code, value: messages) in {'en': en, ...others}.entries) {
      for (final MapEntry(:key, :value) in messages.entries) {
        expect(value.trim(), isNotEmpty, reason: '$code $key');
        expect(en.containsKey(key), isTrue, reason: '$code has $key, which English does not');
      }
    }
  });

  test('every language fills in the same words as English', () {
    for (final MapEntry(key: code, value: messages) in others.entries) {
      for (final MapEntry(:key, :value) in messages.entries) {
        expect(_placeholders(value), _placeholders(en[key]!), reason: '$code $key');
      }
    }
  });

  test('a message is written in the script of its language', () {
    for (final MapEntry(key: code, value: messages) in others.entries) {
      final (from, to) = _scripts[code]!;
      for (final MapEntry(:key, :value) in messages.entries) {
        if (!_hasWords(en[key]!)) continue;
        expect(value.runes.any((r) => r >= from && r <= to), isTrue, reason: '$code $key');
      }
    }
  });

  test('every language has everything English has', () {
    for (final MapEntry(key: code, value: messages) in others.entries) {
      expect([for (final k in en.keys) if (!messages.containsKey(k) && _hasWords(en[k]!)) k], isEmpty, reason: code);
    }
  });
}
