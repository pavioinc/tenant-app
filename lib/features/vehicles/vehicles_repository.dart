import '../../core/api_client.dart';
import '../../l10n/l10n.dart';

const vehicleTypes = ['car', 'bike', 'other'];

/// The words for a type; the type itself is what the server knows.
String vehicleTypeLabel(AppLocalizations l10n, String type) => switch (type) {
  'car' => l10n.vehiclesTypeCar,
  'bike' => l10n.vehiclesTypeBike,
  'other' => l10n.vehiclesTypeOther,
  _ => type,
};

class Vehicle {
  const Vehicle({
    required this.vehicleId,
    required this.plateNumber,
    required this.vehicleType,
    this.color,
  });

  final String vehicleId;
  final String plateNumber;
  final String vehicleType;
  final String? color;

  factory Vehicle.fromJson(Map<String, dynamic> json) => Vehicle(
    vehicleId: json['vehicle_id'] as String,
    plateNumber: json['plate_number'] as String,
    vehicleType: json['vehicle_type'] as String,
    color: json['color'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'vehicle_id': vehicleId,
    'plate_number': plateNumber,
    'vehicle_type': vehicleType,
    'color': ?color,
  };
}

/// What parking one vehicle has. [state] is none, requested, declined, scheduled, active or
/// ending; dates are `YYYY-MM-DD` India days.
class VehicleParking {
  const VehicleParking({
    this.state = 'none',
    this.price = 0,
    this.passId,
    this.spaceLabel,
    this.startsOn,
    this.endsOn,
    this.stopLastDay,
    this.rejectReason,
  });

  final String state;

  /// Paise per month, 0 when parking is free.
  final int price;
  final String? passId;
  final String? spaceLabel;
  final String? startsOn;
  final String? endsOn;

  /// The last day they would still park, and pay for, if they stopped now.
  final String? stopLastDay;
  final String? rejectReason;

  factory VehicleParking.fromJson(Map<String, dynamic> json) => VehicleParking(
    state: json['state'] as String? ?? 'none',
    price: json['price'] as int? ?? 0,
    passId: json['pass_id'] as String?,
    spaceLabel: json['space_label'] as String?,
    startsOn: json['starts_on'] as String?,
    endsOn: json['ends_on'] as String?,
    stopLastDay: json['stop_last_day'] as String?,
    rejectReason: json['reject_reason'] as String?,
  );
}

/// amenity-service's `/tenant/me/parking`.
class Parking {
  const Parking({
    this.canRequest = false,
    this.message,
    this.full = const {},
    this.byVehicle = const {},
  });

  final bool canRequest;

  /// Why they cannot ask, when there is something worth saying.
  final String? message;

  /// The vehicle types the property offers, and whether every space of each is taken.
  final Map<String, bool> full;
  final Map<String, VehicleParking> byVehicle;

  factory Parking.fromJson(Map<String, dynamic> json) => Parking(
    canRequest: json['can_request'] as bool? ?? false,
    message: json['message'] as String?,
    full: {
      for (final type in (json['types'] as List? ?? []))
        type['vehicle_type'] as String: type['full'] as bool,
    },
    byVehicle: {
      for (final vehicle in (json['vehicles'] as List? ?? []))
        vehicle['vehicle_id'] as String: VehicleParking.fromJson(
          vehicle as Map<String, dynamic>,
        ),
    },
  );
}

/// tenant-service's `/tenant/me/vehicles` — tenant-owned CRUD, no manager-facing view —
/// and the parking those vehicles have, which amenity-service looks after.
class VehiclesRepository {
  VehiclesRepository({ApiClient? apiClient}) : _api = apiClient ?? ApiClient();

  final ApiClient _api;

  Future<List<Vehicle>> list(String token) async {
    final body = await _api.get(
      '/api/tenants/v1/tenant/me/vehicles',
      token: token,
    );
    final vehicles = body['vehicles'] as List;
    return vehicles
        .map((v) => Vehicle.fromJson(v as Map<String, dynamic>))
        .toList();
  }

  Future<Vehicle> add(
    String token, {
    required String plateNumber,
    required String vehicleType,
    String? color,
  }) async {
    final body = await _api.post('/api/tenants/v1/tenant/me/vehicles', {
      'plate_number': plateNumber,
      'vehicle_type': vehicleType,
      'color': ?color,
    }, token: token);
    return Vehicle.fromJson(body);
  }

  Future<Parking> parking(String token) async => Parking.fromJson(
    await _api.get('/api/amenities/v1/tenant/me/parking', token: token),
  );

  /// Sending the same [idempotencyKey] again returns the first request instead of a second.
  Future<Parking> requestParking(
    String token, {
    required String vehicleId,
    required String idempotencyKey,
  }) async => Parking.fromJson(
    await _api.post('/api/amenities/v1/tenant/me/parking', {
      'vehicle_id': vehicleId,
      'idempotency_key': idempotencyKey,
    }, token: token),
  );

  /// Withdraws a request, or stops parking at the end of the billing period.
  Future<Parking> stopParking(String token, String passId) async =>
      Parking.fromJson(
        await _api.post(
          '/api/amenities/v1/tenant/me/parking/$passId/stop',
          {},
          token: token,
        ),
      );

  Future<void> delete(String token, String vehicleId) async {
    await _api.delete(
      '/api/tenants/v1/tenant/me/vehicles/$vehicleId',
      token: token,
    );
  }
}
