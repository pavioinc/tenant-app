import 'dart:async';
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pavio_tenant_app/core/api_client.dart';
import 'package:pavio_tenant_app/features/auth/auth_repository.dart';
import 'package:pavio_tenant_app/features/contacts/contacts_repository.dart';
import 'package:pavio_tenant_app/features/contacts/contacts_screen.dart';
import 'package:pavio_tenant_app/l10n/l10n.dart';
import 'package:pavio_tenant_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

// These use the app's real stores, with the plugins' in-memory stand-ins.

const _language = 'pavio.rentals.language';

/// One copy under every key the app has used, in both stores: without a user id (earlier
/// versions), for account-1, and what Home keeps.
const _inPreferences = [
  'payments_invoices',
  'payments_transactions',
  'complaints',
  'rental_info',
  'contacts',
  'renewal_requests',
  'documents',
  'vehicles',
  'guests',
  'u.account-1.complaints',
  'home.account-1.invoices',
];
const _inSecureStorage = [
  'profile',
  'emergency_contacts',
  'u.account-1.profile',
];

Future<void> _phoneWithSavedCopies({String? signedIn}) async {
  SharedPreferences.setMockInitialValues({
    _language: 'en',
    for (final name in _inPreferences) 'pavio.cache.$name': '{}',
  });
  FlutterSecureStorage.setMockInitialValues({
    for (final name in _inSecureStorage) 'pavio.cache.$name': '{}',
    if (signedIn != null) ...{
      'pavio.access_token': 'access',
      'pavio.refresh_token': 'refresh',
      'pavio.user': jsonEncode({
        'user_id': signedIn,
        'name': 'Resident',
        'role': 'tenant',
        'connected': true,
      }),
      'pavio.access_token_expires_at': DateTime(2099).toIso8601String(),
    },
  });
}

/// The saved copies still on the phone.
Future<Set<String>> _savedCopies() async {
  final preferences = await SharedPreferences.getInstance();
  final secure = await const FlutterSecureStorage().readAll();
  return {
    ...preferences.getKeys(),
    ...secure.keys,
  }.where((k) => k.startsWith('pavio.cache.')).toSet();
}

http.Response _json(Map<String, dynamic> body, [int status = 200]) =>
    http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json'},
    );

AuthRepository _auth([Future<http.Response> Function(http.Request)? server]) =>
    AuthRepository(
      apiClient: ApiClient(
        httpClient: MockClient(server ?? (_) async => _json({})),
      ),
    );

Future<http.Response> _signInAs(String userId) async => _json({
  'access_token': 'access-$userId',
  'refresh_token': 'refresh-$userId',
  'expires_at': DateTime(2099).toIso8601String(),
  'user': {
    'user_id': userId,
    'name': userId,
    'role': 'tenant',
    'connected': true,
  },
});

Map<String, dynamic> _contacts(String name) => {
  'contacts': [
    {'id': 'c1', 'name': name, 'role': 'Warden', 'phone': '9000000000'},
  ],
};

Future<void> _openContacts(
  WidgetTester tester,
  Future<http.Response> Function(http.Request) server,
) async {
  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: ContactsScreen(
        authRepository: _auth(),
        contactsRepository: ContactsRepository(
          apiClient: ApiClient(httpClient: MockClient(server)),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<http.Response> _offline(http.Request _) async =>
    throw http.ClientException('offline');

/// Signs in the way the app does.
Future<void> _signIn(String userId) async {
  await _auth(
    (_) => _signInAs(userId),
  ).login(email: '$userId@example.com', password: 'password');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('signing out removes every saved copy and keeps the language', () async {
    await _phoneWithSavedCopies(signedIn: 'account-1');

    await _auth().logout();
    await pumpEventQueue();

    expect(await _savedCopies(), isEmpty);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString(_language), 'en');
  });

  test('an ended session removes every saved copy', () async {
    await _phoneWithSavedCopies(signedIn: 'account-1');
    await const FlutterSecureStorage().write(
      key: 'pavio.access_token_expires_at',
      value: DateTime(2000).toIso8601String(),
    );

    await _auth(
      (_) async => _json({'error': 'x', 'message': 'x'}, 401),
    ).currentSession();
    await pumpEventQueue();

    expect(await _savedCopies(), isEmpty);
  });

  test('signing in removes what was saved for anyone else', () async {
    await _phoneWithSavedCopies();

    await _auth(
      (_) => _signInAs('account-2'),
    ).login(email: 'b@example.com', password: 'password');
    await pumpEventQueue();

    expect(await _savedCopies(), isEmpty);
  });

  testWidgets('starting the app removes copies from an earlier version', (
    tester,
  ) async {
    await _phoneWithSavedCopies();

    await tester.pumpWidget(PavioTenantApp(authRepository: _auth()));
    await tester.pumpAndSettle();

    expect(await _savedCopies(), isEmpty);
  });

  testWidgets('a copy from an earlier version is never shown', (tester) async {
    await _phoneWithSavedCopies(signedIn: 'account-2');
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      'pavio.cache.contacts',
      jsonEncode({
        'data': _contacts('Warden of account-1')['contacts'],
        'cached_at': DateTime(2027).toIso8601String(),
      }),
    );

    await _openContacts(tester, _offline);

    expect(find.text('Warden of account-1'), findsNothing);
  });

  testWidgets('a resident is not shown what was saved for another', (
    tester,
  ) async {
    await _phoneWithSavedCopies();
    await _signIn('account-1');
    await _openContacts(
      tester,
      (_) async => _json(_contacts('Warden of account-1')),
    );
    // The resident's own copy is there for them when there is no connection.
    await _openContacts(tester, _offline);
    expect(find.text('Warden of account-1'), findsOneWidget);

    // Someone else's session, with account-1's copy still on the phone.
    await const FlutterSecureStorage().write(
      key: 'pavio.user',
      value: jsonEncode({
        'user_id': 'account-2',
        'name': 'Other',
        'role': 'tenant',
        'connected': true,
      }),
    );
    await _openContacts(tester, _offline);

    expect(find.text('Warden of account-1'), findsNothing);
  });

  testWidgets('an answer that arrives after sign-out is not saved', (
    tester,
  ) async {
    await _phoneWithSavedCopies();
    await _signIn('account-1');
    final answer = Completer<http.Response>();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: ContactsScreen(
          authRepository: _auth(),
          contactsRepository: ContactsRepository(
            apiClient: ApiClient(httpClient: MockClient((_) => answer.future)),
          ),
        ),
      ),
    );
    await tester.pump();

    await _auth().logout();
    await tester.pump();
    answer.complete(_json(_contacts('Warden of account-1')));
    await tester.pumpAndSettle();

    expect(await _savedCopies(), isEmpty);
  });
}
