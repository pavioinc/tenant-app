import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pavio_tenant_app/core/api_client.dart';
import 'package:pavio_tenant_app/core/cache_store.dart';
import 'package:pavio_tenant_app/core/session_store.dart';
import 'package:pavio_tenant_app/features/auth/auth_repository.dart';
import 'package:pavio_tenant_app/features/complaints/complaint_detail_screen.dart';
import 'package:pavio_tenant_app/features/complaints/complaints_repository.dart';
import 'package:pavio_tenant_app/features/complaints/complaints_screen.dart';
import 'package:pavio_tenant_app/features/rental/rental_repository.dart';
import 'package:pavio_tenant_app/l10n/l10n.dart';
import 'package:pavio_tenant_app/theme/pavio_theme.dart';

import '../../helpers/l10n.dart';
import '../../helpers/layout.dart';

const _codes = ['ml', 'ta', 'hi', 'te'];

/// What people or the server wrote.
final _data = <Pattern>[
  'Ravi',
  'Plumber visiting Thursday',
  'Dripping tap',
  'Fan not working',
  'Corridor light',
  'Door hinge',
  'Loud music',
  'No water',
  'Slow wifi',
  'Still broken',
  'Sent an electrician',
  'complaint not found',
  'Gardening',
  // Hindi and others write the half of the day this way.
  RegExp(r'\b(AM|PM|am|pm)\b'),
];

class _Store implements SecureStore, CacheStore {
  final _values = <String, String>{};
  @override
  Future<void> write(String key, String value) async => _values[key] = value;
  @override
  Future<String?> read(String key) async => _values[key];
  @override
  Future<void> delete(String key) async => _values.remove(key);
}

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

Future<AuthRepository> _auth() async {
  final store = _Store();
  await store.write('pavio.access_token', 'access-token');
  await store.write('pavio.refresh_token', 'refresh-token');
  await store.write(
    'pavio.access_token_expires_at',
    DateTime.now().add(const Duration(minutes: 30)).toIso8601String(),
  );
  await store.write(
    'pavio.user',
    jsonEncode({
      'user_id': 'account-1',
      'name': 'Amit Kumar',
      'role': 'tenant',
      'connected': true,
    }),
  );
  return AuthRepository(sessionStore: SessionStore(storage: store));
}

String _daysAgo(int days) =>
    DateTime.now().subtract(Duration(days: days)).toIso8601String();

Map<String, Object?> _complaint(
  int i,
  String category,
  String description,
  String status, {
  int days = 0,
  Map<String, Object?>? note,
}) => {
  'complaint_id': 'c$i',
  'category': category,
  'description': description,
  'status': status,
  'created_at': _daysAgo(days),
  'latest_note': note,
};

final _complaints = [
  _complaint(
    1,
    'Plumbing',
    'Dripping tap',
    'in_progress',
    days: 6,
    note: {
      'author_type': 'manager',
      'author_name': 'Ravi',
      'body': 'Plumber visiting Thursday',
    },
  ),
  _complaint(
    2,
    'Electrical',
    'Corridor light',
    'open',
    note: {
      'author_type': 'manager',
      'author_name': null,
      'body': 'Plumber visiting Thursday',
    },
  ),
  _complaint(
    3,
    'Furniture',
    'Door hinge',
    'open',
    days: 1,
    note: {
      'author_type': 'tenant',
      'author_name': null,
      'body': 'Still broken',
    },
  ),
  _complaint(4, 'Noise', 'Loud music', 'open', days: 90),
  _complaint(5, 'Cleaning', 'No water', 'resolved', days: 40),
  _complaint(6, 'Internet', 'Slow wifi', 'resolved', days: 3),
  _complaint(7, 'Other', 'Fan not working', 'resolved', days: 2),
];

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 690);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _themed(Widget child) => Theme(data: PavioTheme.light(), child: child);

Future<Widget> _list(http.Client client, {CacheStore? cache}) async {
  final api = ApiClient(httpClient: client);
  return _themed(
    ComplaintsScreen(
      authRepository: await _auth(),
      complaintsRepository: ComplaintsRepository(apiClient: api),
      rentalRepository: RentalRepository(apiClient: api),
      cacheStore: cache ?? _Store(),
    ),
  );
}

/// The list and the room name. [onPost] answers a new request.
http.Client _server(
  List<Object> complaints, {
  Future<http.Response> Function()? onPost,
}) => MockClient((request) async {
  if (request.method == 'POST') return onPost!();
  if (request.url.path.endsWith('/rental')) {
    return _json({
      'bed': {'label': 'B', 'room_name': '204', 'floor_name': 'Floor 1'},
      'agreement': null,
    });
  }
  if (request.url.path.contains('billing-profile')) {
    return _json({'billing_profile': null});
  }
  return _json({'complaints': complaints});
});

void _noEnglish(WidgetTester tester) =>
    expect(latinLeftovers(tester, data: _data), isEmpty);

/// Every row of the list on screen, a little at a time.
Future<void> _noEnglishInList(WidgetTester tester) async {
  final position = tester
      .state<ScrollableState>(find.byType(Scrollable).first)
      .position;
  while (true) {
    _noEnglish(tester);
    if (position.pixels >= position.maxScrollExtent) break;
    position.jumpTo(
      (position.pixels + 250).clamp(0, position.maxScrollExtent).toDouble(),
    );
    await tester.pump();
  }
}

void main() {
  setUpAll(loadAppFonts);

  for (final code in ['en', ..._codes]) {
    final l10n = lookupAppLocalizations(Locale(code));

    testWidgets('$code: both tabs and their counts are whole, with large text too', (tester) async {
      final faults = <String>[];
      for (final (width, scale) in [(360.0, 1.0), (320.0, 1.3), (320.0, 2.0), (320.0, 3.0)]) {
        _phone(tester);
        tester.view.physicalSize = Size(width, 690);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(const SizedBox());
        await pumpInLanguage(tester, await _list(_server([])), code);
        await tester.pumpAndSettle();
        for (final label in [l10n.complaintsOpenTab(0), l10n.complaintsResolvedTab(0)]) {
          faults.addAll([
            for (final fault in textFaults(tester, find.text(label)))
              if (!fault.startsWith('broken word')) '$width x$scale $fault',
          ]);
        }
      }
      expect(faults, isEmpty);
    });

    testWidgets('$code: the chosen category is shown whole', (tester) async {
      _phone(tester);
      await pumpInLanguage(tester, await _list(_server([])), code);
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.complaintsNewRequest));
      await tester.pumpAndSettle();
      final field = find.byType(DropdownButtonFormField<String>);
      for (final category in complaintCategories) {
        final label = complaintCategoryLabel(l10n, category);
        await tester.tap(field);
        await tester.pumpAndSettle();
        await tester.tap(find.text(label).last);
        await tester.pumpAndSettle();
        expect(textFaults(tester, find.descendant(of: field, matching: find.text(label))), isEmpty);
      }
    });

    testWidgets('$code: the open and resolved tabs are whole', (tester) async {
      _phone(tester);
      tester.view.physicalSize = const Size(320, 690);
      await pumpInLanguage(tester, await _list(_server(_complaints)), code);
      await tester.pumpAndSettle();
      for (final label in [l10n.complaintsOpenTab(4), l10n.complaintsResolvedTab(3)]) {
        expect(textFaults(tester, find.text(label)), isEmpty);
      }
    });
  }

  for (final code in _codes) {
    final l10n = lookupAppLocalizations(Locale(code));

    testWidgets('$code: the list, open and resolved', (tester) async {
      _phone(tester);
      await pumpInLanguage(tester, await _list(_server(_complaints)), code);
      await tester.pumpAndSettle();
      expect(find.text(l10n.complaintsOpenTab(4)), findsOneWidget);
      await _noEnglishInList(tester);

      await tester.tap(find.text(l10n.complaintsResolvedTab(3)));
      await tester.pumpAndSettle();
      await _noEnglishInList(tester);
    });

    testWidgets('$code: nothing open, nothing resolved', (tester) async {
      _phone(tester);
      await pumpInLanguage(tester, await _list(_server([])), code);
      await tester.pumpAndSettle();
      expect(find.text(l10n.complaintsEmptyOpen), findsOneWidget);
      _noEnglish(tester);

      await tester.tap(find.text(l10n.complaintsResolvedTab(0)));
      await tester.pumpAndSettle();
      expect(find.text(l10n.complaintsEmptyResolved), findsOneWidget);
      _noEnglish(tester);
    });

    testWidgets('$code: the list not loading, and a kept copy', (tester) async {
      _phone(tester);
      final down = MockClient((_) async => throw http.ClientException('down'));
      await pumpInLanguage(tester, await _list(down), code);
      await tester.pumpAndSettle();
      expect(find.text(l10n.complaintsLoadFailed), findsOneWidget);
      _noEnglish(tester);

      // Narrow, but tall: the shared stale banner gives its message little width beside
      // Retry, which the square test font turns into more lines than a phone would.
      tester.view.physicalSize = const Size(360, 1600);
      final cache = _Store();
      await cache.write(
        'u.account-1.complaints',
        jsonEncode({
          'data': [_complaints.first],
          'cached_at': DateTime(2026, 8, 1, 9, 15).toIso8601String(),
        }),
      );
      await tester.pumpWidget(const SizedBox());
      await pumpInLanguage(tester, await _list(down, cache: cache), code);
      await tester.pumpAndSettle();
      _noEnglish(tester);
    });

    testWidgets('$code: a new request', (tester) async {
      _phone(tester);
      final answers = <Completer<http.Response>>[];
      await pumpInLanguage(
        tester,
        await _list(
          _server(
            [],
            onPost: () {
              answers.add(Completer<http.Response>());
              return answers.last.future;
            },
          ),
        ),
        code,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.complaintsNewRequest));
      await tester.pumpAndSettle();
      _noEnglish(tester);

      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      _noEnglish(tester);
      await tester.tap(find.text(l10n.complaintsCategoryCleaning).last);
      await tester.pumpAndSettle();

      await tester.tap(find.text(l10n.complaintsSubmit));
      await tester.pumpAndSettle();
      expect(find.text(l10n.complaintsDescribeIssue), findsWidgets);
      _noEnglish(tester);

      await tester.enterText(find.byType(TextField), 'Still broken');
      await tester.tap(find.text(l10n.complaintsSubmit));
      await tester.pump();
      expect(find.text(l10n.complaintsSubmitting), findsOneWidget);
      _noEnglish(tester);

      answers.last.completeError(http.ClientException('down'));
      await tester.pumpAndSettle();
      expect(find.text(l10n.complaintsSubmitFailed), findsOneWidget);
      _noEnglish(tester);
    });

    testWidgets('$code: one request and its replies', (tester) async {
      _phone(tester);
      final client = MockClient((request) async {
        if (request.method == 'POST') throw http.ClientException('down');
        return _json({
          'notes': [
            for (final (i, type) in ['manager', 'tenant'].indexed)
              {
                'note_id': 'n$i',
                'author_type': type,
                'author_name': null,
                'body': 'Sent an electrician',
                'created_at': '2026-08-14T01:00:00Z',
              },
          ],
        });
      });
      await pumpInLanguage(
        tester,
        await _detail(client, category: 'Electrical'),
        code,
      );
      await tester.pumpAndSettle();
      expect(find.text(l10n.complaintsPropertyManager), findsOneWidget);
      expect(find.text(l10n.complaintsCategoryElectrical), findsOneWidget);
      _noEnglish(tester);

      await tester.enterText(find.byType(TextField), 'Still broken');
      await tester.tap(find.byIcon(Icons.send_outlined));
      await tester.pumpAndSettle();
      expect(find.text(l10n.complaintsSendFailed), findsOneWidget);
      _noEnglish(tester);
    });

    testWidgets('$code: no replies, and replies not loading', (tester) async {
      _phone(tester);
      await pumpInLanguage(
        tester,
        await _detail(MockClient((_) async => _json({'notes': []}))),
        code,
      );
      await tester.pumpAndSettle();
      expect(find.text(l10n.complaintsNoUpdates), findsOneWidget);
      _noEnglish(tester);

      await tester.pumpWidget(const SizedBox());
      await pumpInLanguage(
        tester,
        await _detail(
          MockClient((_) async => throw http.ClientException('down')),
        ),
        code,
      );
      await tester.pumpAndSettle();
      expect(find.text(l10n.complaintsUpdatesLoadFailed), findsOneWidget);
      _noEnglish(tester);
    });
  }

  test(
    'what is sent stays as it was, and an unknown value is shown as it is',
    () {
      final l10n = lookupAppLocalizations(const Locale('ml'));
      expect(complaintCategories.first, 'Electrical');
      expect(complaintCategoryLabel(l10n, 'Gardening'), 'Gardening');
      expect(complaintStatusLabel(l10n, 'on_hold'), 'on_hold');
    },
  );
}

Future<Widget> _detail(
  http.Client client, {
  String category = 'Plumbing',
}) async => _themed(
  ComplaintDetailScreen(
    complaint: Complaint(
      complaintId: 'c1',
      category: category,
      description: 'Fan not working',
      status: 'in_progress',
      createdAt: '2026-08-14',
    ),
    authRepository: await _auth(),
    complaintsRepository: ComplaintsRepository(
      apiClient: ApiClient(httpClient: client),
    ),
  ),
);
