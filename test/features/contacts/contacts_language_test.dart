import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pavio_tenant_app/core/api_client.dart';
import 'package:pavio_tenant_app/core/cache_store.dart';
import 'package:pavio_tenant_app/core/session_store.dart';
import 'package:pavio_tenant_app/core/url_opener.dart';
import 'package:pavio_tenant_app/features/auth/auth_repository.dart';
import 'package:pavio_tenant_app/features/contacts/contacts_repository.dart';
import 'package:pavio_tenant_app/features/contacts/contacts_screen.dart';
import 'package:pavio_tenant_app/l10n/l10n.dart';
import 'package:pavio_tenant_app/theme/pavio_theme.dart';

import '../../helpers/l10n.dart';

class _NothingOpens implements UrlOpener {
  @override
  Future<bool> open(String url) async => false;
}

class _InMemorySecureStore implements SecureStore {
  final _values = <String, String>{};

  @override
  Future<void> write(String key, String value) async => _values[key] = value;
  @override
  Future<String?> read(String key) async => _values[key];
  @override
  Future<void> delete(String key) async => _values.remove(key);
}

class _InMemoryCacheStore implements CacheStore {
  final _values = <String, String>{};

  @override
  Future<void> write(String key, String value) async => _values[key] = value;
  @override
  Future<String?> read(String key) async => _values[key];
  @override
  Future<void> delete(String key) async => _values.remove(key);
}

http.Response _json(Map<String, dynamic> body, int status) =>
    http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

Future<AuthRepository> _connectedAuth() async {
  final store = _InMemorySecureStore();
  await store.write('pavio.access_token', 'access-token');
  await store.write('pavio.refresh_token', 'refresh-token');
  await store.write('pavio.access_token_expires_at', DateTime.now().add(const Duration(minutes: 30)).toIso8601String());
  await store.write(
    'pavio.user',
    jsonEncode({'user_id': 'account-1', 'name': 'Amit Kumar', 'role': 'tenant', 'connected': true}),
  );
  return AuthRepository(sessionStore: SessionStore(storage: store));
}

const _contacts = [
  {'name': 'Asha Manager', 'email': 'asha@example.com', 'phone': '+919876500000', 'role': 'manager'},
  {'name': 'Anitha K', 'email': null, 'phone': '+919895077410', 'role': 'owner'},
  {'name': 'Ravi Menon', 'email': 'ravi@example.com', 'phone': null, 'role': 'caretaker'},
];

/// Names, the avatar initials, addresses, and a role this app does not know.
const _data = ['Asha Manager', 'Anitha K', 'Ravi Menon', 'asha@example.com', 'caretaker', 'AM', 'AK', 'RM'];

Future<void> _pump(WidgetTester tester, String code, Future<http.Response> Function(http.Request) handler) async {
  tester.view.physicalSize = const Size(360, 690);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final screen = ContactsScreen(
    authRepository: await _connectedAuth(),
    contactsRepository: ContactsRepository(apiClient: ApiClient(httpClient: MockClient(handler))),
    cacheStore: _InMemoryCacheStore(),
    urlOpener: _NothingOpens(),
  );
  await pumpInLanguage(tester, Theme(data: PavioTheme.light(), child: screen), code);
  await tester.pumpAndSettle();
}

void main() {
  for (final code in ['ml', 'ta', 'hi', 'te']) {
    final words = lookupAppLocalizations(Locale(code));

    testWidgets('$code: the list, roles, buttons and what is said when no app opens', (tester) async {
      await _pump(tester, code, (_) async => _json({'contacts': _contacts}, 200));
      expect(find.text(words.contactsTitle), findsOneWidget);
      expect(find.text(words.contactsRoleManager), findsOneWidget);
      expect(find.text(words.contactsRoleOwner), findsOneWidget);
      expect(find.text('caretaker'), findsOneWidget);
      expect(latinLeftovers(tester, data: _data), isEmpty);

      await tester.tap(find.text(words.contactsCall));
      await tester.pumpAndSettle();
      expect(find.text(words.contactsNoPhoneApp('+919876500000')), findsOneWidget);
      expect(latinLeftovers(tester, data: _data), isEmpty);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.tap(find.text(words.authEmail));
      await tester.pumpAndSettle();
      expect(find.text(words.contactsNoEmailApp('asha@example.com')), findsOneWidget);
      expect(latinLeftovers(tester, data: _data), isEmpty);
    });

    testWidgets('$code: no contacts, and a list that could not be loaded', (tester) async {
      await _pump(tester, code, (_) async => _json({'contacts': []}, 200));
      expect(find.text(words.contactsEmpty), findsOneWidget);
      expect(latinLeftovers(tester), isEmpty);

      await tester.pumpWidget(const SizedBox());
      await _pump(tester, code, (_) async => throw Exception('offline'));
      expect(find.text(words.contactsLoadFailed), findsOneWidget);
      expect(find.text(words.profileTryAgain), findsOneWidget);
      expect(latinLeftovers(tester), isEmpty);
    });
  }
}
