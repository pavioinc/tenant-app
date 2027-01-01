import '../amenities/amenities_repository.dart';
import '../food/food_repository.dart';
import '../food/food_times.dart';
import '../../l10n/l10n.dart';

enum AgendaKind { meal, booking, laundry }

/// One thing with a time on it: a meal, a booked slot, or laundry coming back.
class AgendaItem {
  const AgendaItem({
    required this.kind,
    required this.at,
    required this.title,
    this.detail,
    this.veg,
    this.now = false,
  });

  final AgendaKind kind;

  /// When it happens, as an instant. Shown in India time, like the rest of the hostel.
  final DateTime at;
  final String title;
  final String? detail;
  final bool? veg;

  /// Happening at this moment.
  final bool now;
}

/// What the resident has coming, soonest first. Past meals, skipped meals and finished
/// bookings are left out.
List<AgendaItem> buildAgenda({
  required DateTime now,
  required AppLocalizations l10n,
  FoodOverview? food,
  List<Booking> bookings = const [],
  List<ServiceOrder> orders = const [],
  int limit = 4,
}) {
  final items = <AgendaItem>[
    if (food != null && food.available) ..._meals(food, now, l10n),
    for (final booking in bookings)
      if (booking.isCurrent && booking.endsAt.isAfter(now))
        _booking(booking, now, l10n),
    for (final order in orders)
      if ((order.status == 'received' || order.status == 'in_progress') &&
          (order.expectedReadyAt?.isAfter(now) ?? false))
        AgendaItem(
          kind: AgendaKind.laundry,
          at: order.expectedReadyAt!,
          title: l10n.homeLaundryReady(order.amenityName),
        ),
  ]..sort((a, b) => a.at.compareTo(b.at));
  return items.take(limit).toList();
}

Iterable<AgendaItem> _meals(
  FoodOverview food,
  DateTime now,
  AppLocalizations l10n,
) sync* {
  for (final day in food.days) {
    for (final meal in day.meals) {
      final from = _indiaInstant(day.date, meal.servesFrom);
      final to = _indiaInstant(day.date, meal.servesTo);
      if (!to.isAfter(now)) continue;
      final ordered = meal.orders.map((o) => o.itemName).join(', ');
      final onPlan = meal.covered && !meal.skipped && !meal.paused;
      if (meal.collected || (!onPlan && ordered.isEmpty)) continue;
      final serving = !from.isAfter(now);
      final what = onPlan ? meal.dishes : ordered;
      yield AgendaItem(
        kind: AgendaKind.meal,
        at: from,
        title: meal.name,
        detail: serving
            ? [?what, l10n.homeServingUntil(mealTime(meal.servesTo))].join('\n')
            : what,
        veg: onPlan ? meal.veg : null,
        now: serving,
      );
    }
  }
}

AgendaItem _booking(Booking booking, DateTime now, AppLocalizations l10n) {
  final started = !booking.startsAt.isAfter(now);
  final detail = booking.status == 'in_use'
      ? l10n.homeInUseUntil(clockTime(booking.endsAt))
      : booking.canStart
      ? l10n.homeReadyToStart(booking.unitLabel)
      : booking.unitLabel;
  return AgendaItem(
    kind: AgendaKind.booking,
    at: booking.startsAt,
    title: booking.amenityName,
    detail: detail,
    now: started,
  );
}

/// The instant of an India calendar day and "HH:MM" time.
DateTime _indiaInstant(String day, String hhmm) {
  final date = DateTime.parse(day);
  return DateTime.utc(
    date.year,
    date.month,
    date.day,
    int.parse(hhmm.substring(0, 2)),
    int.parse(hhmm.substring(3, 5)),
  ).subtract(const Duration(hours: 5, minutes: 30));
}
