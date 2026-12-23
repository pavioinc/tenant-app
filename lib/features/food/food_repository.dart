import '../../core/api_client.dart';
import '../../core/remembered.dart';
import 'food_models.dart';

export 'food_models.dart';

/// amenity-service's resident food routes.
class FoodRepository {
  FoodRepository({ApiClient? apiClient}) : _api = apiClient ?? ApiClient();

  final ApiClient _api;
  static const _base = '/api/amenities/v1/tenant/me/food';

  Future<FoodOverview> overview(String token) async =>
      FoodOverview.fromJson(await _api.get(_base, token: token));

  /// What Home shows: the last answer kept on the phone, then the server's.
  Stream<Remembered<FoodOverview>> watchOverview(
    Future<String> token,
    Memory memory,
  ) => memory.watch(
        'food',
        () async => _api.get(_base, token: await token),
        FoodOverview.fromJson,
      );

  Future<FoodOverview> join(String token, String planId) async =>
      FoodOverview.fromJson(
        await _api.post('$_base/plan', {'plan_id': planId}, token: token),
      );

  /// The plan ends the day before the first meals that are still open.
  Future<void> leave(String token) => _api.delete('$_base/plan', token: token);

  Future<FoodOverview> setSkip(
    String token, {
    required String mealId,
    required String date,
    required bool skipped,
  }) async => FoodOverview.fromJson(
    await _api.put('$_base/skips', {
      'meal_id': mealId,
      'date': date,
      'skipped': skipped,
    }, token: token),
  );

  Future<FoodOverview> pause(String token, String from, String to) async =>
      FoodOverview.fromJson(
        await _api.post('$_base/pauses', {
          'from': from,
          'to': to,
        }, token: token),
      );

  Future<FoodOverview> endPause(String token, String pauseId) async =>
      FoodOverview.fromJson(
        await _api.post('$_base/pauses/$pauseId/end', {}, token: token),
      );

  /// Sending the same [idempotencyKey] again returns the first order instead of a second.
  Future<FoodOverview> order(
    String token, {
    required String itemId,
    required String date,
    required int quantity,
    required String idempotencyKey,
  }) async => FoodOverview.fromJson(
    await _api.post('$_base/orders', {
      'item_id': itemId,
      'date': date,
      'quantity': quantity,
      'idempotency_key': idempotencyKey,
    }, token: token),
  );

  Future<FoodOverview> cancelOrder(String token, String preorderId) async =>
      FoodOverview.fromJson(
        await _api.post('$_base/orders/$preorderId/cancel', {}, token: token),
      );

  Future<FoodOverview> setReminders(String token, bool enabled) async =>
      FoodOverview.fromJson(
        await _api.put('$_base/reminders', {'enabled': enabled}, token: token),
      );
}
