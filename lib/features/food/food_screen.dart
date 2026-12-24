import 'package:material_ui/material_ui.dart';
import '../../core/api_client.dart';
import '../../core/date_utils.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../amenities/amenities_repository.dart';
import '../amenities/code_screen.dart';
import '../auth/auth_repository.dart';
import '../payments/money.dart';
import 'extra_sheet.dart';
import 'food_repository.dart';
import 'food_times.dart';
import 'meal_row.dart';
import 'plan_cards.dart';

/// The week's meals a day at a time, and the resident's plan.
class FoodScreen extends StatefulWidget {
  const FoodScreen({
    super.key,
    required this.auth,
    required this.repository,
    this.codes,
    this.clock = DateTime.now,
  });

  final AuthRepository auth;
  final FoodRepository repository;

  /// Where the resident's code comes from; it is the same one laundry uses.
  final AmenitiesRepository? codes;
  final DateTime Function() clock;

  @override
  State<FoodScreen> createState() => _FoodScreenState();
}

class _FoodScreenState extends State<FoodScreen> {
  FoodOverview? _overview;
  String? _date;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<String> _token() async {
    final session = await widget.auth.currentSession();
    if (session == null) throw StateError('no active session');
    return session.accessToken;
  }

  Future<void> _load() async {
    try {
      final overview = await widget.repository.overview(await _token());
      if (!mounted) return;
      setState(() {
        _overview = overview;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _error = error is ApiException
            ? error.message
            : 'Could not load. Pull down to try again',
      );
    }
  }

  void _say(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));

  /// Runs one change at a time and shows what the server holds afterwards.
  Future<void> _change(
    Future<FoodOverview> Function(String token) action,
    String done,
  ) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final overview = await action(await _token());
      if (!mounted) return;
      setState(() => _overview = overview);
      _say(done);
    } catch (error) {
      if (mounted) {
        _say(
          error is ApiException
              ? error.message
              : 'That did not work. Try again',
        );
      }
      // Something may have closed while the screen was up.
      await _load();
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<bool> _confirm(
    String title,
    String body, {
    required String yes,
    required String no,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(no),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(yes),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _skip(Meal meal, String date, bool skipped) {
    final credit = _overview?.plan?.skipCredit ?? 0;
    final meals = '${meal.name} ${dayInWords(date, widget.clock())}';
    return _change(
      (token) => widget.repository.setSkip(
        token,
        mealId: meal.mealId,
        date: date,
        skipped: skipped,
      ),
      !skipped
          ? '$meals is back on'
          : credit > 0
          ? '$meals skipped. ${formatPaise(credit)} comes off your next invoice'
          : '$meals skipped',
    );
  }

  Future<void> _cancelOrder(Preorder order) async {
    final sure = await _confirm(
      'Cancel ${order.itemName}?',
      'There is no charge.',
      yes: 'Cancel order',
      no: 'Keep it',
    );
    if (!sure || !mounted) return;
    await _change(
      (token) => widget.repository.cancelOrder(token, order.preorderId),
      'Order cancelled',
    );
  }

  Future<void> _addExtra(Meal meal, String date) async {
    final overview = await showModalBottomSheet<FoodOverview>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ExtraSheet(
        auth: widget.auth,
        repository: widget.repository,
        meal: meal,
        date: date,
        clock: widget.clock,
      ),
    );
    if (!mounted) return;
    if (overview == null) return _load();
    setState(() => _overview = overview);
    _say('Ordered');
  }

  Future<void> _join(PlanOffer offer) async {
    final sure = await _confirm(
      'Join ${offer.name}?',
      '${formatPaise(offer.price)} a month, billed with your rent. It starts on '
          '${formatDisplayDate(offer.startsOn)}, and you pay only for the days from then.'
          '${offer.compulsory ? ' You cannot leave this plan.' : ''}',
      yes: 'Join plan',
      no: 'Not now',
    );
    if (!sure || !mounted) return;
    await _change(
      (token) => widget.repository.join(token, offer.planId),
      'You are on ${offer.name}',
    );
  }

  Future<void> _leave(MealPlan plan) async {
    final sure = await _confirm(
      'Leave ${plan.name}?',
      'Meals already being cooked are still served. Days you have paid for and '
          'will not eat come off your next invoice.',
      yes: 'Leave plan',
      no: 'Stay on it',
    );
    if (!sure || !mounted) return;
    await _change((token) async {
      await widget.repository.leave(token);
      return widget.repository.overview(token);
    }, 'You have left the plan');
  }

  Future<void> _pause(MealPlan plan) async {
    final first = DateTime.parse(plan.earliestPause);
    final last = plan.endsOn == null
        ? first.add(const Duration(days: 180))
        : DateTime.parse(plan.endsOn!);
    final range = await showDateRangePicker(
      context: context,
      firstDate: first,
      lastDate: last,
      helpText: 'Days you will be away',
      saveText: 'Pause',
    );
    if (range == null || !mounted) return;
    String day(DateTime date) => date.toIso8601String().substring(0, 10);
    await _change(
      (token) =>
          widget.repository.pause(token, day(range.start), day(range.end)),
      'Meals paused ${dayRange(day(range.start), day(range.end))}',
    );
  }

  Future<void> _endPause(Pause pause) => _change(
    (token) => widget.repository.endPause(token, pause.pauseId),
    'Pause ended',
  );

  Future<void> _showCode() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => CodeScreen(
          auth: widget.auth,
          repository: widget.codes ?? AmenitiesRepository(),
          clock: widget.clock,
          hint: 'Show this where you collect your food.',
        ),
      ),
    );
    // A meal may have been handed over while it was up.
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Food')),
    body: RefreshIndicator(onRefresh: _load, child: _body()),
  );

  Widget _body() {
    final overview = _overview;
    if (overview == null || !overview.available) {
      return ListView(
        padding: const EdgeInsets.all(PavioSpacing.s24),
        children: [
          if (overview != null)
            Text(
              'No meals are served here yet.',
              style: PavioText.body,
              textAlign: TextAlign.center,
            )
          else if (_error == null)
            const Center(child: CircularProgressIndicator())
          else ...[
            Text(_error!, style: PavioText.body, textAlign: TextAlign.center),
            TextButton(onPressed: _load, child: const Text('Try again')),
          ],
        ],
      );
    }

    final now = widget.clock();
    final day = overview.days.firstWhere(
      (d) => d.date == _date,
      orElse: () => overview.days.first,
    );
    final today = overview.days.first;
    // Something to hand over today.
    final toCollect = today.meals.any(
      (m) =>
          !m.collected &&
          (m.orders.isNotEmpty || (m.covered && !m.skipped && !m.paused)),
    );
    final plan = overview.plan;
    final offers = <Widget>[
      if (overview.offers.isNotEmpty) ...[
        Text(plan == null ? 'Meal plans' : 'Join again', style: PavioText.h3),
        const SizedBox(height: PavioSpacing.s12),
        for (final offer in overview.offers) ...[
          PlanOfferCard(
            offer: offer,
            onJoin: _busy ? null : () => _join(offer),
          ),
          const SizedBox(height: PavioSpacing.s12),
        ],
        const SizedBox(height: PavioSpacing.s12),
      ],
    ];

    return ListView(
      padding: const EdgeInsets.all(PavioSpacing.s16),
      children: [
        if (_error != null) Text(_error!, style: _muted),
        if (overview.message != null) ...[
          Container(
            padding: const EdgeInsets.all(PavioSpacing.s16),
            decoration: BoxDecoration(
              color: PavioColors.warningTint,
              borderRadius: BorderRadius.circular(PavioRadius.card),
            ),
            child: Text(
              overview.message!,
              style: PavioText.body.copyWith(
                color: PavioColors.warningTextOnTint,
              ),
            ),
          ),
          const SizedBox(height: PavioSpacing.s16),
        ],
        // With no plan and nothing coming today, joining one comes first.
        if (plan == null && !toCollect) ...offers,
        if (toCollect) ...[
          // Elevated, so it takes the app's button shape and height from the theme.
          ElevatedButton.icon(
            onPressed: _showCode,
            icon: const Icon(Icons.qr_code_2),
            label: const Text('Show my code'),
          ),
          const SizedBox(height: PavioSpacing.s16),
        ],
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final each in overview.days)
                Padding(
                  padding: const EdgeInsets.only(right: PavioSpacing.s8),
                  child: ChoiceChip(
                    label: Text(dayLabel(each.date, now)),
                    selected: each.date == day.date,
                    showCheckmark: false,
                    selectedColor: PavioColors.primary700,
                    backgroundColor: PavioColors.white,
                    labelStyle: PavioText.label.copyWith(
                      color: each.date == day.date
                          ? PavioColors.white
                          : PavioColors.ink700,
                    ),
                    onSelected: (_) => setState(() => _date = each.date),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: PavioSpacing.s16),
        for (final meal in day.meals)
          MealRow(
            key: ValueKey('${day.date}:${meal.mealId}'),
            meal: meal,
            now: now,
            last: meal == day.meals.last,
            onSkip: _busy ? null : (skip) => _skip(meal, day.date, skip),
            onCancelOrder: _busy ? null : _cancelOrder,
            onAddExtra: _busy ? null : () => _addExtra(meal, day.date),
          ),
        if (plan != null) ...[
          CurrentPlanCard(
            plan: plan,
            today: today.date,
            onPause: _busy ? null : () => _pause(plan),
            onEndPause: _busy ? null : _endPause,
            onLeave: _busy ? null : () => _leave(plan),
          ),
          const SizedBox(height: PavioSpacing.s24),
        ],
        if (plan != null || toCollect) ...offers,
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: overview.reminders,
          onChanged: _busy
              ? null
              : (on) => _change(
                  (token) => widget.repository.setReminders(token, on),
                  on ? 'Reminders on' : 'Reminders off',
                ),
          title: Text(
            'Remind me before a meal closes',
            style: PavioText.sectionTitle,
          ),
        ),
        if (overview.creditLimit != null)
          Text(
            '${formatPaise(overview.creditOwed!)} of your '
            '${formatPaise(overview.creditLimit!)} limit for extras is in use',
            style: _muted,
          ),
      ],
    );
  }

  TextStyle get _muted =>
      PavioText.bodySmall.copyWith(color: PavioColors.ink500);
}
