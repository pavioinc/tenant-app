import '../../core/api_client.dart';
import '../../core/remembered.dart';
import 'service_models.dart';

export 'service_models.dart';

/// Something a resident can book by the slot, such as a washing machine.
class Amenity {
  const Amenity({
    required this.amenityId,
    required this.name,
    required this.description,
    required this.price,
    required this.advanceDays,
    required this.cancelCutoffMinutes,
    required this.lateCancelFee,
    required this.noShowFee,
    required this.graceMinutes,
    required this.freeLeftThisMonth,
  });

  final String amenityId;
  final String name;
  final String? description;
  final int price;
  final int advanceDays;
  final int cancelCutoffMinutes;
  final int lateCancelFee;
  final int noShowFee;
  final int graceMinutes;
  final int freeLeftThisMonth;

  factory Amenity.fromJson(Map<String, dynamic> json) => Amenity(
    amenityId: json['amenity_id'] as String,
    name: json['name'] as String,
    description: json['description'] as String?,
    price: json['price'] as int,
    advanceDays: json['advance_days'] as int,
    cancelCutoffMinutes: json['cancel_cutoff_minutes'] as int,
    lateCancelFee: json['late_cancel_fee'] as int,
    noShowFee: json['no_show_fee'] as int,
    graceMinutes: json['grace_minutes'] as int,
    freeLeftThisMonth: json['free_left_this_month'] as int,
  );
}

class AmenityOverview {
  const AmenityOverview({
    required this.canBook,
    required this.message,
    required this.creditLimit,
    required this.creditOwed,
    required this.amenities,
    this.services = const [],
  });

  final bool canBook;

  /// Why booking is not possible, in words for the resident.
  final String? message;
  final int? creditLimit;
  final int? creditOwed;
  final List<Amenity> amenities;
  final List<Service> services;

  factory AmenityOverview.fromJson(Map<String, dynamic> json) {
    final credit = json['credit'] as Map<String, dynamic>?;
    return AmenityOverview(
      canBook: json['can_book'] as bool,
      message: json['message'] as String?,
      creditLimit: credit?['limit'] as int?,
      creditOwed: credit?['owed'] as int?,
      amenities: (json['amenities'] as List)
          .map((a) => Amenity.fromJson(a as Map<String, dynamic>))
          .toList(),
      services: (json['services'] as List? ?? const [])
          .map((s) => Service.fromJson(s as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Unit {
  const Unit({required this.unitId, required this.label});

  final String unitId;
  final String label;

  factory Unit.fromJson(Map<String, dynamic> json) =>
      Unit(unitId: json['unit_id'] as String, label: json['label'] as String);
}

class Slot {
  const Slot({
    required this.startsAt,
    required this.endsAt,
    required this.mine,
    required this.freeUnits,
  });

  final DateTime startsAt;
  final DateTime endsAt;
  final bool mine;
  final List<Unit> freeUnits;

  factory Slot.fromJson(Map<String, dynamic> json) => Slot(
    startsAt: DateTime.parse(json['starts_at'] as String),
    endsAt: DateTime.parse(json['ends_at'] as String),
    mine: json['mine'] as bool,
    freeUnits: (json['units'] as List)
        .map((u) => Unit.fromJson(u as Map<String, dynamic>))
        .toList(),
  );
}

class SlotDay {
  const SlotDay({required this.open, required this.price, required this.slots});

  final bool open;

  /// What a booking on this day costs; 0 while free ones are left that month.
  final int price;
  final List<Slot> slots;

  factory SlotDay.fromJson(Map<String, dynamic> json) => SlotDay(
    open: json['open'] as bool,
    price: json['price'] as int,
    slots: (json['slots'] as List)
        .map((s) => Slot.fromJson(s as Map<String, dynamic>))
        .toList(),
  );
}

class Booking {
  const Booking({
    required this.bookingId,
    required this.amenityName,
    required this.unitLabel,
    required this.startsAt,
    required this.endsAt,
    required this.price,
    required this.status,
    required this.startBy,
    required this.canStart,
    required this.canCancel,
    required this.cancelFee,
  });

  final String bookingId;
  final String amenityName;
  final String unitLabel;
  final DateTime startsAt;
  final DateTime endsAt;
  final int price;
  final String status;
  final DateTime? startBy;
  final bool canStart;
  final bool canCancel;
  final int cancelFee;

  bool get isCurrent => status == 'booked' || status == 'in_use';

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
    bookingId: json['booking_id'] as String,
    amenityName: json['amenity_name'] as String,
    unitLabel: json['unit_label'] as String,
    startsAt: DateTime.parse(json['starts_at'] as String),
    endsAt: DateTime.parse(json['ends_at'] as String),
    price: json['price'] as int,
    status: json['status'] as String,
    startBy: json['start_by'] == null
        ? null
        : DateTime.parse(json['start_by'] as String),
    canStart: json['can_start'] as bool,
    canCancel: json['can_cancel'] as bool,
    cancelFee: json['cancel_fee'] as int,
  );
}

/// amenity-service's resident routes.
class AmenitiesRepository {
  AmenitiesRepository({ApiClient? apiClient}) : _api = apiClient ?? ApiClient();

  final ApiClient _api;
  static const _base = '/api/amenities/v1/tenant/me';

  Future<AmenityOverview> overview(String token) async =>
      AmenityOverview.fromJson(
        await _api.get('$_base/amenities', token: token),
      );

  /// [date] is an India calendar day, YYYY-MM-DD.
  Future<SlotDay> slots(String token, String amenityId, String date) async =>
      SlotDay.fromJson(
        await _api.get(
          '$_base/amenities/$amenityId/slots?date=$date',
          token: token,
        ),
      );

  static List<Booking> _bookings(Map<String, dynamic> body) =>
      (body['bookings'] as List)
          .map((b) => Booking.fromJson(b as Map<String, dynamic>))
          .toList();

  Future<List<Booking>> bookings(String token) async =>
      _bookings(await _api.get('$_base/bookings', token: token));

  /// Sending the same [idempotencyKey] again returns the first booking instead of a second.
  Future<Booking> book(
    String token, {
    required String amenityId,
    required String unitId,
    required DateTime startsAt,
    required String idempotencyKey,
  }) async => Booking.fromJson(
    await _api.post('$_base/bookings', {
      'amenity_id': amenityId,
      'unit_id': unitId,
      'starts_at': startsAt.toUtc().toIso8601String(),
      'idempotency_key': idempotencyKey,
    }, token: token),
  );

  Future<Booking> cancel(String token, String bookingId) async =>
      Booking.fromJson(
        await _api.post('$_base/bookings/$bookingId/cancel', {}, token: token),
      );

  static List<ServiceOrder> _orders(Map<String, dynamic> body) =>
      (body['orders'] as List)
          .map((o) => ServiceOrder.fromJson(o as Map<String, dynamic>))
          .toList();

  Future<List<ServiceOrder>> orders(String token) async =>
      _orders(await _api.get('$_base/orders', token: token));

  // What Home shows: the last answer kept on the phone, then the server's.

  Stream<Remembered<AmenityOverview>> watchOverview(
    Future<String> token,
    Memory memory,
  ) => memory.watch(
    'amenities',
    () async => _api.get('$_base/amenities', token: await token),
    AmenityOverview.fromJson,
  );

  Stream<Remembered<List<Booking>>> watchBookings(
    Future<String> token,
    Memory memory,
  ) => memory.watch(
    'bookings',
    () async => _api.get('$_base/bookings', token: await token),
    _bookings,
  );

  Stream<Remembered<List<ServiceOrder>>> watchOrders(
    Future<String> token,
    Memory memory,
  ) => memory.watch(
    'orders',
    () async => _api.get('$_base/orders', token: await token),
    _orders,
  );

  /// Sending the same [idempotencyKey] again returns the first request instead of a second.
  Future<ServiceOrder> requestOrder(
    String token, {
    required String amenityId,
    required String dropOffDate,
    required int estimatedCount,
    required String? note,
    required String idempotencyKey,
  }) async => ServiceOrder.fromJson(
    await _api.post('$_base/orders', {
      'amenity_id': amenityId,
      'drop_off_date': dropOffDate,
      'estimated_count': estimatedCount,
      'note': note,
      'idempotency_key': idempotencyKey,
    }, token: token),
  );

  Future<ServiceOrder> cancelOrder(String token, String orderId) async =>
      ServiceOrder.fromJson(
        await _api.post('$_base/orders/$orderId/cancel', {}, token: token),
      );

  Future<ServiceOrder> reportOrder(
    String token,
    String orderId,
    String message,
  ) async => ServiceOrder.fromJson(
    await _api.post('$_base/orders/$orderId/report', {
      'message': message,
    }, token: token),
  );

  /// A new code each time; the one before stops working.
  Future<ResidentCode> issueCode(String token) async =>
      ResidentCode.fromJson(await _api.post('$_base/code', {}, token: token));

  /// [code] is the text of the QR code on the machine.
  Future<Booking> scanMachine(String token, String code) async =>
      Booking.fromJson(
        await _api.post('$_base/machine-scan', {'code': code}, token: token),
      );
}
