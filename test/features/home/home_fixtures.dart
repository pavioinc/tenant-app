import 'dart:async';
import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pavio_tenant_app/core/api_client.dart';
import 'package:pavio_tenant_app/core/cache_store.dart';
import 'package:pavio_tenant_app/core/session_store.dart';
import 'package:pavio_tenant_app/features/amenities/amenities_repository.dart';
import 'package:pavio_tenant_app/features/auth/auth_repository.dart';
import 'package:pavio_tenant_app/features/complaints/complaints_repository.dart';
import 'package:pavio_tenant_app/features/documents/documents_repository.dart';
import 'package:pavio_tenant_app/features/food/food_repository.dart';
import 'package:pavio_tenant_app/features/home/home_screen.dart';
import 'package:pavio_tenant_app/features/payments/payments_repository.dart';
import 'package:pavio_tenant_app/features/rental/rental_repository.dart';
import 'package:pavio_tenant_app/theme/pavio_theme.dart';

/// 1:00 PM in India on 9 January 2027.
final homeNow = DateTime.utc(2027, 1, 9, 7, 30);

/// What the phone has kept, in memory.
class HomeCache implements CacheStore {
  final values = <String, String>{};
  @override
  Future<void> write(String key, String value) async => values[key] = value;
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> delete(String key) async => values.remove(key);
}

class _Store implements SecureStore {
  final _values = <String, String>{};
  @override
  Future<void> write(String key, String value) async => _values[key] = value;
  @override
  Future<String?> read(String key) async => _values[key];
  @override
  Future<void> delete(String key) async => _values.remove(key);
}

Map<String, dynamic> _meal(
  String name,
  String from,
  String to,
  String dishes,
) => {
  'meal_id': name,
  'name': name,
  'serves_from': from,
  'serves_to': to,
  'cutoff_at': '2027-01-09T01:00:00.000Z',
  'open': false,
  'dishes': dishes,
  'veg': true,
  'covered': true,
  'paused': false,
  'skipped': false,
  'collected': false,
  'orders': <Object>[],
  'extras': <Object>[],
};

/// Everything Home asks for, answered for one connected resident.
class HomeServer {
  HomeServer({
    this.totalDue = 750000,
    this.dueDate = '2027-01-15',
    this.rentDown = false,
    this.food = true,
    this.amenities = true,
    bool? booked,
    this.orderStatus,
    this.leaseEnds = '2027-12-31',
    this.leaseStatus = 'signed',
    this.dropOffDate = '2027-01-08',
    this.readyAt,
    this.bookingStatus = 'booked',
    this.canStart = false,
    this.bills = 1,
    this.complaints = 1,
    this.documents = 0,
  }) : booked = booked ?? amenities;

  int totalDue;
  final String dueDate;
  bool rentDown;
  final bool food;
  final bool amenities;
  final bool booked;
  final String? orderStatus;
  final String leaseEnds;
  final String leaseStatus;
  final String dropOffDate;
  final String? readyAt;
  final String bookingStatus;
  final bool canStart;
  final int bills;
  final int complaints;
  final int documents;

  /// What the phone has kept. Reused by every [app] built from this server, so a second
  /// one is a second launch.
  final cache = HomeCache();

  /// Every path asked for, in order.
  final requests = <String>[];

  /// While true no request reaches the server.
  bool offline = false;

  /// What the server says to a refresh token: 200 gives new tokens, 401 ends the session,
  /// 503 is an outage.
  int refreshStatus = 200;

  /// While set, requests wait for it before being answered.
  Completer<void>? hold;

  /// How often [requests] mentions part of [path].
  int asked(String path) => requests.where((r) => r.contains(path)).length;

  Object _body(String path) {
    if (path.endsWith('/auth/v1/refresh')) {
      return refreshStatus == 200
          ? {
              'access_token': 'new-access',
              'refresh_token': 'new-refresh',
              'expires_at': DateTime.now()
                  .add(const Duration(minutes: 30))
                  .toIso8601String(),
            }
          : {'error': 'invalid_refresh_token', 'message': 'refused'};
    }
    if (path.endsWith('/payments/v1/tenant/me/invoices')) {
      return {
        'invoices': [
          for (var i = 0; i < (totalDue > 0 ? bills : 0); i++)
            {
              'invoice_id': 'i$i',
              'amount': totalDue,
              'currency': 'INR',
              'due_date': dueDate,
              'status': 'pending',
            },
        ],
        'total_due': totalDue,
      };
    }
    if (path.endsWith('/complaints')) {
      return {
        'complaints': [
          for (var i = 0; i < complaints; i++)
            {
              'complaint_id': 'c$i',
              'category': 'Plumbing',
              'description': 'Tap leaks',
              'status': 'open',
              'created_at': '2027-01-07',
            },
        ],
      };
    }
    if (path.endsWith('/tenants/v1/tenant/me/rental')) {
      return {
        'bed': {'label': 'C', 'room_name': '204', 'floor_name': 'Second floor'},
        'agreement': {
          'agreement_id': 'a1',
          'status': leaseStatus,
          'monthly_rent': 750000,
          'security_deposit': 1500000,
          'start_date': '2026-01-01',
          'end_date': leaseEnds,
        },
      };
    }
    if (path.endsWith('/billing-profile')) return {'billing_profile': null};
    if (path.endsWith('/documents')) {
      return {
        'documents': [
          for (var i = 0; i < documents; i++)
            {
              'document_id': 'd$i',
              'label': 'ID proof',
              'content_type': 'application/pdf',
              'uploaded_at': '2027-01-01',
            },
        ],
      };
    }
    if (path.endsWith('/tenant/me/food')) {
      return {
        'available': food,
        'can_order': food,
        'message': null,
        'reminders': false,
        'credit': null,
        'plan': null,
        'plans': <Object>[],
        'days': [
          {
            'date': '2027-01-09',
            'meals': [
              _meal('Breakfast', '08:00', '09:30', 'Idli and chutney'),
              _meal('Lunch', '12:30', '14:00', 'Rice, sambar and thoran'),
              _meal('Dinner', '19:30', '21:00', 'Chapati and dal'),
            ],
          },
        ],
      };
    }
    if (path.endsWith('/amenities')) {
      return {
        'can_book': true,
        'message': null,
        'credit': null,
        'amenities': [
          if (amenities)
            {
              'amenity_id': 'washer',
              'name': 'Washing machine',
              'description': null,
              'price': 5000,
              'advance_days': 2,
              'cancel_cutoff_minutes': 60,
              'late_cancel_fee': 0,
              'no_show_fee': 0,
              'grace_minutes': 15,
              'free_left_this_month': 0,
            },
        ],
      };
    }
    if (path.endsWith('/bookings')) {
      return {
        'bookings': [
          if (booked)
            {
              'booking_id': 'b1',
              'amenity_name': 'Washing machine',
              'unit_label': 'Machine 2',
              'starts_at': '2027-01-09T10:30:00.000Z',
              'ends_at': '2027-01-09T11:30:00.000Z',
              'price': 5000,
              'status': bookingStatus,
              'start_by': '2027-01-09T10:45:00.000Z',
              'can_start': canStart,
              'can_cancel': true,
              'cancel_fee': 0,
            },
        ],
      };
    }
    if (path.endsWith('/tenant/me/orders')) {
      return {
        'orders': [
          if (orderStatus != null)
            {
              'order_id': 'o1',
              'amenity_name': 'Ironing',
              'status': orderStatus,
              'drop_off_date': dropOffDate,
              'estimated_count': 6,
              'lines': <Object>[],
              'total': 6000,
              'expected_ready_at': readyAt,
              'collected_at': null,
              'charged': false,
              'can_cancel': false,
              'can_report': false,
              'report': null,
            },
        ],
      };
    }
    return <String, Object>{};
  }

  Future<Widget> app({
    Duration refreshAfter = const Duration(minutes: 1),
    String userId = 'account-1',
    bool tokenExpired = false,
  }) async {
    final store = _Store();
    await store.write('pavio.access_token', 'access-token');
    await store.write('pavio.refresh_token', 'refresh-token');
    await store.write(
      'pavio.access_token_expires_at',
      (tokenExpired
              ? DateTime.now().subtract(const Duration(minutes: 10))
              : DateTime.now().add(const Duration(minutes: 30)))
          .toIso8601String(),
    );
    await store.write(
      'pavio.user',
      jsonEncode({
        'user_id': userId,
        'name': 'Amit Kumar',
        'role': 'tenant',
        'connected': true,
        'org_id': 'org-1',
        'property_id': 'prop-1',
        'tenant_id': 'tenant-1',
      }),
    );
    final api = ApiClient(
      httpClient: MockClient((request) async {
        requests.add(request.url.path);
        final refreshing = request.url.path.endsWith('/auth/v1/refresh');
        final down = refreshing
            ? refreshStatus != 200
            : rentDown && request.url.path.contains('/payments/');
        // What the server says is settled when the request arrives, as on a real one;
        // a held request answers late with what was true then.
        final payload = jsonEncode(
          down ? {'error': 'down'} : _body(request.url.path),
        );
        await hold?.future;
        if (offline) throw http.ClientException('offline');
        return http.Response(
          payload,
          refreshing ? refreshStatus : (down ? 503 : 200),
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    return MaterialApp(
      theme: PavioTheme.light(),
      home: HomeScreen(
        authRepository: AuthRepository(
          apiClient: api,
          sessionStore: SessionStore(storage: store),
        ),
        paymentsRepository: PaymentsRepository(apiClient: api),
        complaintsRepository: ComplaintsRepository(apiClient: api),
        rentalRepository: RentalRepository(apiClient: api),
        documentsRepository: DocumentsRepository(apiClient: api),
        amenitiesRepository: AmenitiesRepository(apiClient: api),
        foodRepository: FoodRepository(apiClient: api),
        cacheStore: cache,
        refreshAfter: refreshAfter,
        clock: () => homeNow,
      ),
    );
  }
}
