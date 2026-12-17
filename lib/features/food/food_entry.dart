import 'package:flutter/material.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../amenities/slot_times.dart';
import '../auth/auth_repository.dart';
import 'food_repository.dart';
import 'food_screen.dart';
import 'food_times.dart';

/// The next meal the resident has coming, such as "Dinner today: Dal and rice".
String? nextMeal(FoodOverview overview, DateTime now) {
  final time = indiaClock(now).toIso8601String().substring(11, 16);
  final today = indiaDay(now);
  for (final day in overview.days) {
    for (final meal in day.meals) {
      if (day.date == today && meal.servesTo.compareTo(time) <= 0) continue;
      final ordered = meal.orders.map((o) => o.itemName).join(', ');
      final onPlan = meal.covered && !meal.skipped && !meal.paused;
      if (meal.collected || (!onPlan && ordered.isEmpty)) continue;
      final what = onPlan ? meal.dishes : ordered;
      final when = '${meal.name} ${dayInWords(day.date, now)}';
      return what == null ? when : '$when: $what';
    }
  }
  return null;
}

/// The way into food from Home, saying what is next. It takes no space at a property that
/// serves no meals, or while that is not known.
class FoodEntry extends StatefulWidget {
  const FoodEntry({
    super.key,
    required this.auth,
    this.repository,
    this.clock = DateTime.now,
  });

  final AuthRepository auth;
  final FoodRepository? repository;
  final DateTime Function() clock;

  @override
  State<FoodEntry> createState() => _FoodEntryState();
}

class _FoodEntryState extends State<FoodEntry> {
  late final FoodRepository _repository = widget.repository ?? FoodRepository();
  FoodOverview? _overview;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final session = await widget.auth.currentSession();
      if (session == null) return;
      final overview = await _repository.overview(session.accessToken);
      if (mounted) setState(() => _overview = overview);
    } catch (_) {
      // Non-fatal, like the other Home summaries.
    }
  }

  Future<void> _open() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FoodScreen(
          auth: widget.auth,
          repository: _repository,
          clock: widget.clock,
        ),
      ),
    );
    // A skip or an order changes what comes next.
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final overview = _overview;
    if (overview == null || !overview.available) return const SizedBox.shrink();
    final radius = BorderRadius.circular(PavioRadius.card);
    return Padding(
      padding: const EdgeInsets.only(top: PavioSpacing.s12),
      child: Material(
        color: PavioColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: const BorderSide(color: PavioColors.line),
        ),
        child: ListTile(
          shape: RoundedRectangleBorder(borderRadius: radius),
          leading: const Icon(
            Icons.restaurant_outlined,
            color: PavioColors.ink500,
          ),
          title: Text('Food', style: PavioText.body),
          subtitle: Text(
            nextMeal(overview, widget.clock()) ?? 'Menu and meal plans',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PavioText.bodySmall.copyWith(color: PavioColors.ink500),
          ),
          trailing: const Icon(Icons.chevron_right, color: PavioColors.ink500),
          onTap: _open,
        ),
      ),
    );
  }
}
