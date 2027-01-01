import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pavio_tenant_app/core/api_client.dart';
import 'package:pavio_tenant_app/core/cache_store.dart';
import 'package:pavio_tenant_app/core/session_store.dart';
import 'package:pavio_tenant_app/features/auth/auth_repository.dart';
import 'package:pavio_tenant_app/features/vehicles/vehicles_repository.dart';
import 'package:pavio_tenant_app/features/vehicles/vehicles_screen.dart';
import 'package:pavio_tenant_app/theme/pavio_theme.dart';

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

http.Response _json(Map<String, dynamic> body, int status) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

Widget _wrap(Widget child) =>
    MaterialApp(theme: PavioTheme.light(), home: child);

Future<AuthRepository> _connectedAuth() async {
  final store = _InMemorySecureStore();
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
      'org_id': 'org-1',
      'property_id': 'prop-1',
      'tenant_id': 'tenant-1',
    }),
  );
  return AuthRepository(sessionStore: SessionStore(storage: store));
}

void main() {
  testWidgets('shows an empty state with no vehicles', (tester) async {
    final auth = await _connectedAuth();
    final client = MockClient((request) async => _json({'vehicles': []}, 200));

    await tester.pumpWidget(
      _wrap(
        VehiclesScreen(
          authRepository: auth,
          vehiclesRepository: VehiclesRepository(
            apiClient: ApiClient(httpClient: client),
          ),
          cacheStore: _InMemoryCacheStore(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('No vehicles yet'), findsOneWidget);
    // Inline dashed row, not a FAB, per the 1h mock — always present, empty or not.
    expect(find.text('Add a vehicle'), findsOneWidget);
  });

  testWidgets('lists a vehicle with a mono plate and type icon (1h mock)', (
    tester,
  ) async {
    final auth = await _connectedAuth();
    final client = MockClient(
      (request) async => _json({
        'vehicles': [
          {
            'vehicle_id': 'vehicle-1',
            'plate_number': 'KA01AB1234',
            'vehicle_type': 'car',
            'color': 'White',
          },
        ],
      }, 200),
    );

    await tester.pumpWidget(
      _wrap(
        VehiclesScreen(
          authRepository: auth,
          vehiclesRepository: VehiclesRepository(
            apiClient: ApiClient(httpClient: client),
          ),
          cacheStore: _InMemoryCacheStore(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('KA01AB1234'), findsOneWidget);
    expect(find.text('Car · White'), findsOneWidget);
    expect(find.byIcon(Icons.directions_car), findsOneWidget);
    // No bare delete icon any more — it's behind the overflow menu.
    expect(find.byIcon(Icons.delete_outline), findsNothing);
    expect(find.byIcon(Icons.more_vert), findsOneWidget);
  });

  testWidgets('a two-wheeler gets the two_wheeler icon', (tester) async {
    final auth = await _connectedAuth();
    final client = MockClient(
      (request) async => _json({
        'vehicles': [
          {
            'vehicle_id': 'vehicle-1',
            'plate_number': 'KL07CE4412',
            'vehicle_type': 'bike',
            'color': 'Black',
          },
        ],
      }, 200),
    );

    await tester.pumpWidget(
      _wrap(
        VehiclesScreen(
          authRepository: auth,
          vehiclesRepository: VehiclesRepository(
            apiClient: ApiClient(httpClient: client),
          ),
          cacheStore: _InMemoryCacheStore(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.two_wheeler), findsOneWidget);
  });

  testWidgets(
    'adds a vehicle from the inline dashed row and reloads the list',
    (tester) async {
      final auth = await _connectedAuth();
      var posted = false;
      var listCount = 0;
      final client = MockClient((request) async {
        if (request.method == 'POST') {
          posted = true;
          return _json({
            'vehicle_id': 'vehicle-1',
            'plate_number': 'KA01AB1234',
            'vehicle_type': 'car',
            'color': null,
          }, 201);
        }
        listCount += 1;
        if (listCount == 1) return _json({'vehicles': []}, 200);
        return _json({
          'vehicles': [
            {
              'vehicle_id': 'vehicle-1',
              'plate_number': 'KA01AB1234',
              'vehicle_type': 'car',
              'color': null,
            },
          ],
        }, 200);
      });

      await tester.pumpWidget(
        _wrap(
          VehiclesScreen(
            authRepository: auth,
            vehiclesRepository: VehiclesRepository(
              apiClient: ApiClient(httpClient: client),
            ),
            cacheStore: _InMemoryCacheStore(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add a vehicle'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'KA01AB1234');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(posted, isTrue);
      expect(find.text('KA01AB1234'), findsOneWidget);
    },
  );

  testWidgets(
    'deletes a vehicle via the overflow menu, still behind a confirm dialog',
    (tester) async {
      final auth = await _connectedAuth();
      var deleted = false;
      var listCount = 0;
      final client = MockClient((request) async {
        if (request.method == 'DELETE') {
          deleted = true;
          return http.Response('', 204);
        }
        listCount += 1;
        if (listCount == 1) {
          return _json({
            'vehicles': [
              {
                'vehicle_id': 'vehicle-1',
                'plate_number': 'KA01AB1234',
                'vehicle_type': 'car',
                'color': null,
              },
            ],
          }, 200);
        }
        return _json({'vehicles': []}, 200);
      });

      await tester.pumpWidget(
        _wrap(
          VehiclesScreen(
            authRepository: auth,
            vehiclesRepository: VehiclesRepository(
              apiClient: ApiClient(httpClient: client),
            ),
            cacheStore: _InMemoryCacheStore(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete…'));
      await tester.pumpAndSettle();
      expect(deleted, isFalse);

      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();

      expect(deleted, isTrue);
      expect(find.text('KA01AB1234'), findsNothing);
    },
  );

  testWidgets('shows cached data with a stale banner when offline', (
    tester,
  ) async {
    final auth = await _connectedAuth();
    final cache = _InMemoryCacheStore();
    await cache.write(
      'u.account-1.vehicles',
      jsonEncode({
        'data': [
          {
            'vehicle_id': 'vehicle-1',
            'plate_number': 'KA01AB1234',
            'vehicle_type': 'car',
            'color': 'White',
          },
        ],
        'cached_at': DateTime(2026, 8, 1, 9, 15).toIso8601String(),
      }),
    );
    final client = MockClient(
      (request) async => throw const SocketException('no route to host'),
    );

    await tester.pumpWidget(
      _wrap(
        VehiclesScreen(
          authRepository: auth,
          vehiclesRepository: VehiclesRepository(
            apiClient: ApiClient(httpClient: client),
          ),
          cacheStore: cache,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('KA01AB1234'), findsOneWidget);
    expect(find.textContaining('Showing saved data from'), findsOneWidget);
  });

  Map<String, dynamic> parkingOf(
    Map<String, dynamic> row, {
    bool canRequest = true,
    bool full = false,
    String? message,
  }) => {
    'can_request': canRequest,
    'message': message,
    'types': [
      {'vehicle_type': 'bike', 'price': 30000, 'full': full},
    ],
    'vehicles': [
      {'vehicle_id': 'vehicle-1', 'price': 30000, ...row},
    ],
  };

  /// One bike, and whatever parking it has. Posts are recorded and answered with [after].
  Future<List<http.Request>> showBike(
    WidgetTester tester,
    Map<String, dynamic> parking, {
    Map<String, dynamic>? after,
  }) async {
    final posts = <http.Request>[];
    final client = MockClient((request) async {
      if (request.method == 'POST') {
        posts.add(request);
        return _json(after ?? parking, 201);
      }
      if (request.url.path.endsWith('/parking')) return _json(parking, 200);
      return _json({
        'vehicles': [
          {
            'vehicle_id': 'vehicle-1',
            'plate_number': 'KL07CE4412',
            'vehicle_type': 'bike',
          },
        ],
      }, 200);
    });
    await tester.pumpWidget(
      _wrap(
        VehiclesScreen(
          authRepository: await _connectedAuth(),
          vehiclesRepository: VehiclesRepository(
            apiClient: ApiClient(httpClient: client),
          ),
          cacheStore: _InMemoryCacheStore(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return posts;
  }

  testWidgets('asks for parking after confirming the price', (tester) async {
    final posts = await showBike(
      tester,
      parkingOf({'state': 'none'}),
      after: parkingOf({'state': 'requested', 'pass_id': 'pass-1'}),
    );

    await tester.tap(find.text('Request parking · ₹300 a month'));
    await tester.pumpAndSettle();
    expect(posts, isEmpty);
    await tester.tap(find.text('Send request'));
    await tester.pumpAndSettle();

    expect(posts.single.url.path, '/api/amenities/v1/tenant/me/parking');
    expect(jsonDecode(posts.single.body)['vehicle_id'], 'vehicle-1');
    expect(
      find.text('Parking requested · waiting for the hostel'),
      findsOneWidget,
    );
  });

  testWidgets('names the last day before stopping', (tester) async {
    final posts = await showBike(
      tester,
      parkingOf({
        'state': 'active',
        'pass_id': 'pass-1',
        'space_label': 'B4',
        'starts_on': '2027-01-10',
        'stop_last_day': '2027-01-31',
      }),
    );
    expect(find.text('Parking · space B4 · ₹300 a month'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stop parking…'));
    await tester.pumpAndSettle();
    expect(find.textContaining('until 31 Jan 2027'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Stop parking'));
    await tester.pumpAndSettle();

    expect(
      posts.single.url.path,
      '/api/amenities/v1/tenant/me/parking/pass-1/stop',
    );
  });

  testWidgets('asks to withdraw a request before removing the vehicle', (
    tester,
  ) async {
    await showBike(
      tester,
      parkingOf({'state': 'requested', 'pass_id': 'pass-1'}),
    );
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    expect(find.text('Withdraw request…'), findsOneWidget);
    await tester.tap(find.text('Delete…'));
    await tester.pumpAndSettle();
    expect(find.text('Withdraw the parking request first.'), findsOneWidget);
    expect(find.text('Remove vehicle?'), findsNothing);
  });

  testWidgets('shows why a request was declined and lets them ask again', (
    tester,
  ) async {
    await showBike(
      tester,
      parkingOf({'state': 'declined', 'reject_reason': 'No room'}),
    );
    expect(find.text('Parking declined: No room'), findsOneWidget);
    expect(find.text('Request parking · ₹300 a month'), findsOneWidget);
  });

  testWidgets('offers nothing when full, and says why when they cannot ask', (
    tester,
  ) async {
    await showBike(tester, parkingOf({'state': 'none'}, full: true));
    expect(find.text('No parking space free'), findsOneWidget);
    expect(find.textContaining('Request parking'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await showBike(
      tester,
      parkingOf(
        {'state': 'none'},
        canRequest: false,
        message: 'Ask the hostel to set up your rent billing first.',
      ),
    );
    expect(
      find.text('Ask the hostel to set up your rent billing first.'),
      findsOneWidget,
    );
    expect(find.textContaining('Request parking'), findsNothing);
  });

  testWidgets('a vehicle asked to be deleted twice is deleted once', (
    tester,
  ) async {
    final auth = await _connectedAuth();
    var sent = 0;
    final answer = Completer<http.Response>();
    final client = MockClient((request) {
      if (request.method == 'DELETE') {
        sent++;
        return answer.future;
      }
      return Future.value(
        _json({
          'vehicles': [
            {
              'vehicle_id': 'vehicle-1',
              'plate_number': 'KA01AB1234',
              'vehicle_type': 'car',
              'color': null,
            },
          ],
        }, 200),
      );
    });
    await tester.pumpWidget(
      _wrap(
        VehiclesScreen(
          authRepository: auth,
          vehiclesRepository: VehiclesRepository(
            apiClient: ApiClient(httpClient: client),
          ),
          cacheStore: _InMemoryCacheStore(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> ask() async {
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete…'), warnIfMissed: false);
      await tester.pumpAndSettle();
      // No question while one vehicle is already being deleted.
      if (find.text('Remove').evaluate().isEmpty) return;
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
    }

    await ask();
    await ask();
    expect(sent, 1);

    answer.complete(http.Response('', 204));
    await tester.pumpAndSettle();
  });

  // The Navigator already drops a second pointer tap while a dialog opens, so
  // these two call the control's handler twice, as a second activation would.
  testWidgets(
    'Request parking pressed twice asks once, and Cancel can be undone',
    (tester) async {
      final posts = await showBike(
        tester,
        parkingOf({'state': 'none'}),
        after: parkingOf({'state': 'requested', 'pass_id': 'pass-1'}),
      );
      final request = find.text('Request parking · ₹300 a month');

      final button = tester.widget<TextButton>(
        find.ancestor(of: request, matching: find.byType(TextButton)),
      );
      button.onPressed!();
      button.onPressed!();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(posts, isEmpty);

      await tester.tap(request);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send request'));
      await tester.pumpAndSettle();
      expect(posts, hasLength(1));
    },
  );

  testWidgets('two asks to stop parking ask once, and Cancel can be undone', (
    tester,
  ) async {
    final posts = await showBike(
      tester,
      parkingOf({
        'state': 'active',
        'pass_id': 'pass-1',
        'starts_on': '2027-01-10',
        'stop_last_day': '2027-01-31',
      }),
    );

    final menu = tester.widget<PopupMenuButton<String>>(
      find.byType(PopupMenuButton<String>),
    );
    menu.onSelected!('stop');
    menu.onSelected!('stop');
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(posts, isEmpty);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stop parking…'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Stop parking'));
    await tester.pumpAndSettle();
    expect(posts, hasLength(1));
  });

  testWidgets('parking can be asked for again after a request that failed', (
    tester,
  ) async {
    var sent = 0;
    final client = MockClient((request) async {
      if (request.method == 'POST') {
        sent++;
        throw const SocketException('offline');
      }
      if (request.url.path.endsWith('/parking')) {
        return _json(parkingOf({'state': 'none'}), 200);
      }
      return _json({
        'vehicles': [
          {
            'vehicle_id': 'vehicle-1',
            'plate_number': 'KL07CE4412',
            'vehicle_type': 'bike',
          },
        ],
      }, 200);
    });
    await tester.pumpWidget(
      _wrap(
        VehiclesScreen(
          authRepository: await _connectedAuth(),
          vehiclesRepository: VehiclesRepository(
            apiClient: ApiClient(httpClient: client),
          ),
          cacheStore: _InMemoryCacheStore(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> ask() async {
      await tester.tap(find.text('Request parking · ₹300 a month'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send request'));
      await tester.pumpAndSettle();
      // The message lies over the row's button on a short screen.
      tester
          .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
          .removeCurrentSnackBar();
      await tester.pumpAndSettle();
    }

    await ask();
    await ask();
    expect(sent, 2);
  });
}
