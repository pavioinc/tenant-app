/// What amenity-service says about a resident's food. Every change answers with the whole
/// picture, so there is one shape to read.
class FoodOverview {
  const FoodOverview({
    required this.available,
    required this.canOrder,
    required this.message,
    required this.reminders,
    required this.creditLimit,
    required this.creditOwed,
    required this.plan,
    required this.offers,
    required this.days,
  });

  /// False where the property serves no meals.
  final bool available;
  final bool canOrder;

  /// Why ordering is not possible, in words for the resident.
  final String? message;
  final bool reminders;
  final int? creditLimit;
  final int? creditOwed;

  /// The plan the resident is on now, if any.
  final MealPlan? plan;

  /// Plans they can join.
  final List<PlanOffer> offers;
  final List<FoodDay> days;

  factory FoodOverview.fromJson(Map<String, dynamic> json) {
    final credit = json['credit'] as Map<String, dynamic>?;
    final plan = json['plan'] as Map<String, dynamic>?;
    return FoodOverview(
      available: json['available'] as bool,
      canOrder: json['can_order'] as bool,
      message: json['message'] as String?,
      reminders: json['reminders'] as bool,
      creditLimit: credit?['limit'] as int?,
      creditOwed: credit?['owed'] as int?,
      plan: plan == null ? null : MealPlan.fromJson(plan),
      offers: _list(json['plans'], PlanOffer.fromJson),
      days: _list(json['days'], FoodDay.fromJson),
    );
  }
}

List<T> _list<T>(Object? rows, T Function(Map<String, dynamic>) read) =>
    (rows as List).map((r) => read(r as Map<String, dynamic>)).toList();

class MealPlan {
  const MealPlan({
    required this.name,
    required this.price,
    required this.startsOn,
    required this.endsOn,
    required this.compulsory,
    required this.skipCredit,
    required this.skipsUsed,
    required this.maxSkips,
    required this.earliestPause,
    required this.pauses,
  });

  final String name;

  /// Paise a month.
  final int price;
  final String startsOn;

  /// Set once the resident has left, to the last day they are served.
  final String? endsOn;
  final bool compulsory;

  /// Paise given back for a skipped meal.
  final int skipCredit;
  final int skipsUsed;

  /// Null is no limit.
  final int? maxSkips;
  final String earliestPause;
  final List<Pause> pauses;

  factory MealPlan.fromJson(Map<String, dynamic> json) => MealPlan(
    name: json['name'] as String,
    price: json['price'] as int,
    startsOn: json['starts_on'] as String,
    endsOn: json['ends_on'] as String?,
    compulsory: json['compulsory'] as bool,
    skipCredit: json['skip_credit'] as int,
    skipsUsed: json['skips_used'] as int,
    maxSkips: json['max_skips'] as int?,
    earliestPause: json['earliest_pause'] as String,
    pauses: _list(json['pauses'], Pause.fromJson),
  );
}

class Pause {
  const Pause({required this.pauseId, required this.from, required this.to});

  final String pauseId;
  final String from;
  final String to;

  factory Pause.fromJson(Map<String, dynamic> json) => Pause(
    pauseId: json['pause_id'] as String,
    from: json['from'] as String,
    to: json['to'] as String,
  );
}

class PlanOffer {
  const PlanOffer({
    required this.planId,
    required this.name,
    required this.price,
    required this.compulsory,
    required this.skipCredit,
    required this.maxSkips,
    required this.meals,
    required this.startsOn,
  });

  final String planId;
  final String name;
  final int price;
  final bool compulsory;
  final int skipCredit;
  final int? maxSkips;
  final List<String> meals;

  /// The first day every meal of the plan can still be cooked for them.
  final String startsOn;

  factory PlanOffer.fromJson(Map<String, dynamic> json) => PlanOffer(
    planId: json['plan_id'] as String,
    name: json['name'] as String,
    price: json['price'] as int,
    compulsory: json['compulsory'] as bool,
    skipCredit: json['skip_credit'] as int,
    maxSkips: json['max_skips'] as int?,
    meals: (json['meals'] as List).cast<String>(),
    startsOn: json['starts_on'] as String,
  );
}

class FoodDay {
  const FoodDay({required this.date, required this.meals});

  final String date;
  final List<Meal> meals;

  factory FoodDay.fromJson(Map<String, dynamic> json) => FoodDay(
    date: json['date'] as String,
    meals: _list(json['meals'], Meal.fromJson),
  );
}

/// One meal on one day.
class Meal {
  const Meal({
    required this.mealId,
    required this.name,
    required this.servesFrom,
    required this.servesTo,
    required this.cutoffAt,
    required this.open,
    required this.dishes,
    required this.veg,
    required this.covered,
    required this.paused,
    required this.skipped,
    required this.collected,
    required this.orders,
    required this.extras,
  });

  final String mealId;
  final String name;

  /// India time, HH:MM.
  final String servesFrom;
  final String servesTo;

  /// When this day's meal stops taking changes.
  final DateTime cutoffAt;
  final bool open;
  final String? dishes;
  final bool? veg;

  /// Part of the resident's plan on this day.
  final bool covered;
  final bool paused;
  final bool skipped;
  final bool collected;
  final List<Preorder> orders;
  final List<Extra> extras;

  factory Meal.fromJson(Map<String, dynamic> json) => Meal(
    mealId: json['meal_id'] as String,
    name: json['name'] as String,
    servesFrom: json['serves_from'] as String,
    servesTo: json['serves_to'] as String,
    cutoffAt: DateTime.parse(json['cutoff_at'] as String),
    open: json['open'] as bool,
    dishes: json['dishes'] as String?,
    veg: json['veg'] as bool?,
    covered: json['covered'] as bool,
    paused: json['paused'] as bool,
    skipped: json['skipped'] as bool,
    collected: json['collected'] as bool,
    orders: _list(json['orders'], Preorder.fromJson),
    extras: _list(json['extras'], Extra.fromJson),
  );
}

/// Something ordered ahead for a meal.
class Preorder {
  const Preorder({
    required this.preorderId,
    required this.itemName,
    required this.quantity,
    required this.amount,
    required this.canCancel,
  });

  final String preorderId;
  final String itemName;
  final int quantity;
  final int amount;
  final bool canCancel;

  factory Preorder.fromJson(Map<String, dynamic> json) => Preorder(
    preorderId: json['preorder_id'] as String,
    itemName: json['item_name'] as String,
    quantity: json['quantity'] as int,
    amount: json['amount'] as int,
    canCancel: json['can_cancel'] as bool,
  );
}

/// Something that can be ordered for a meal.
class Extra {
  const Extra({
    required this.itemId,
    required this.name,
    required this.price,
    required this.veg,
    required this.left,
  });

  final String itemId;
  final String name;
  final int price;
  final bool veg;

  /// Portions left that day; null is no limit.
  final int? left;

  factory Extra.fromJson(Map<String, dynamic> json) => Extra(
    itemId: json['item_id'] as String,
    name: json['name'] as String,
    price: json['price'] as int,
    veg: json['veg'] as bool,
    left: json['left'] as int?,
  );
}
