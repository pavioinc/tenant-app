import 'package:material_ui/material_ui.dart';
import '../../core/api_client.dart';
import '../../core/date_utils.dart';
import '../../l10n/l10n.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../../widgets/pavio_button.dart';
import '../../widgets/pavio_fit.dart';
import '../auth/auth_repository.dart';
import '../payments/money.dart';
import 'amenities_repository.dart';
import 'slot_times.dart';

/// One amenity's free times by day, and booking one. Pops true when a booking was made.
class SlotsScreen extends StatefulWidget {
  const SlotsScreen({
    super.key,
    required this.auth,
    required this.repository,
    required this.amenity,
    this.clock = DateTime.now,
  });

  final AuthRepository auth;
  final AmenitiesRepository repository;
  final Amenity amenity;
  final DateTime Function() clock;

  @override
  State<SlotsScreen> createState() => _SlotsScreenState();
}

class _SlotsScreenState extends State<SlotsScreen> {
  late String _date = indiaDay(widget.clock());
  SlotDay? _day;
  Object? _error;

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
    final date = _date;
    setState(() {
      _day = null;
      _error = null;
    });
    try {
      final day = await widget.repository.slots(
        await _token(),
        widget.amenity.amenityId,
        date,
      );
      // A slower answer for a day that is no longer selected is dropped.
      if (mounted && date == _date) setState(() => _day = day);
    } catch (error) {
      if (mounted && date == _date) setState(() => _error = error);
    }
  }

  Future<void> _choose(Slot slot, int price) async {
    final booked = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ConfirmSheet(
        amenity: widget.amenity,
        slot: slot,
        price: price,
        book: (unit, key) async => widget.repository.book(
          await _token(),
          amenityId: widget.amenity.amenityId,
          unitId: unit.unitId,
          startsAt: slot.startsAt,
          idempotencyKey: key,
        ),
      ),
    );
    if (!mounted) return;
    if (booked == true) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.amenitiesBooked)));
      Navigator.of(context).pop(true);
    } else {
      // The sheet may have been closed after "someone has just taken that slot".
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = widget.clock();
    final days = [
      for (var i = 0; i <= widget.amenity.advanceDays; i++)
        indiaDay(now.add(Duration(days: i))),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(widget.amenity.name)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(PavioSpacing.s16),
            child: Row(
              children: [
                for (final day in days)
                  Padding(
                    padding: const EdgeInsets.only(right: PavioSpacing.s8),
                    child: _DayPill(
                      day: day,
                      label: isNamedDay(day, now)
                          ? dayLabel(day, now)
                          : weekdayShort(day),
                      selected: day == _date,
                      onTap: () {
                        _date = day;
                        _load();
                      },
                    ),
                  ),
              ],
            ),
          ),
          Expanded(child: _slots(now)),
        ],
      ),
    );
  }

  Widget _slots(DateTime now) {
    final l10n = context.l10n;
    final failure = _error;
    if (failure != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              failure is ApiException
                  ? failure.message
                  : l10n.amenitiesSlotsLoadFailed,
              style: PavioText.body,
              textAlign: TextAlign.center,
            ),
            TextButton(onPressed: _load, child: Text(l10n.amenitiesTryAgain)),
          ],
        ),
      );
    }
    final day = _day;
    if (day == null) return const Center(child: CircularProgressIndicator());
    if (day.slots.isEmpty) {
      return Center(
        child: Text(
          day.open ? l10n.amenitiesNoTimesLeft : l10n.amenitiesNotOpenYet,
          style: PavioText.body,
        ),
      );
    }
    final first = day.slots.first;
    final length = durationWords(first.endsAt.difference(first.startsAt));
    // With more than one machine, every open time says how many are left, one included.
    final several = day.slots.any((s) => s.freeUnits.length > 1);
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: PavioSpacing.s16),
      children: [
        Text(
          day.price == 0
              ? l10n.amenitiesSlotsNoCharge(length)
              : l10n.amenitiesSlotsPrice(formatPaise(day.price), length),
          style: PavioText.bodySmall.copyWith(color: PavioColors.ink700),
        ),
        for (final part in DayPart.values)
          if (day.slots.any((s) => dayPart(s.startsAt) == part)) ...[
            const SizedBox(height: PavioSpacing.s20),
            Text(_partName(l10n, part), style: PavioText.label),
            const SizedBox(height: PavioSpacing.s8),
            LayoutBuilder(
              builder: (context, constraints) {
                // Three to a row, so a whole day is taken in at a glance.
                final width = (constraints.maxWidth - 2 * PavioSpacing.s8) / 3;
                return Wrap(
                  spacing: PavioSpacing.s8,
                  runSpacing: PavioSpacing.s8,
                  children: [
                    for (final slot in day.slots.where(
                      (s) => dayPart(s.startsAt) == part,
                    ))
                      SizedBox(
                        width: width,
                        child: _TimeTile(
                          slot: slot,
                          countFree: several,
                          onTap: () => _choose(slot, day.price),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        const SizedBox(height: PavioSpacing.s24),
      ],
    );
  }
}

String _partName(AppLocalizations l10n, DayPart part) => switch (part) {
  DayPart.morning => l10n.amenitiesMorning,
  DayPart.afternoon => l10n.amenitiesAfternoon,
  DayPart.evening => l10n.amenitiesEvening,
};

/// A day to pick: its name over its date.
class _DayPill extends StatelessWidget {
  const _DayPill({
    required this.day,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String day;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colour = selected ? PavioColors.white : PavioColors.ink900;
    final radius = BorderRadius.circular(PavioRadius.card);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? PavioColors.primary700 : PavioColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? PavioColors.primary700 : PavioColors.line,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 76),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: PavioSpacing.s12,
                vertical: PavioSpacing.s8,
              ),
              child: Column(
                children: [
                  Text(label, style: PavioText.caption.copyWith(color: colour)),
                  Text(
                    '${DateTime.parse(day).day}',
                    style: PavioText.h2.copyWith(color: colour),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One time: free to take, already the resident's, or gone.
class _TimeTile extends StatelessWidget {
  const _TimeTile({
    required this.slot,
    required this.countFree,
    required this.onTap,
  });

  final Slot slot;
  final bool countFree;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final full = !slot.mine && slot.freeUnits.isEmpty;
    final free = !slot.mine && !full;
    final radius = BorderRadius.circular(PavioRadius.button);
    final note = slot.mine
        ? context.l10n.amenitiesSlotYours
        : full
        ? context.l10n.amenitiesSlotFull
        : countFree
        ? context.l10n.amenitiesSlotFree(slot.freeUnits.length)
        : null;
    return Semantics(
      button: true,
      enabled: free,
      child: Material(
        color: slot.mine
            ? PavioColors.primary100
            : full
            ? PavioColors.canvas
            : PavioColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: slot.mine
                ? PavioColors.primary700
                : full
                ? PavioColors.canvas
                : PavioColors.ink300,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: free ? onTap : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: PavioSpacing.buttonHeightMobile + PavioSpacing.s8,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  clockTime(slot.startsAt),
                  style: PavioText.sectionTitle.copyWith(
                    color: full ? PavioColors.ink500 : PavioColors.ink900,
                    decoration: full ? TextDecoration.lineThrough : null,
                  ),
                ),
                // "Yours" is one word, shrunk rather than broken where the tile is too narrow.
                if (note != null)
                  slot.mine
                      ? Padding(
                          padding: const EdgeInsets.symmetric(horizontal: PavioSpacing.s4),
                          child: PavioShrink(child: Text(note, style: PavioText.caption)),
                        )
                      : Text(note, style: PavioText.caption),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What it costs and what happens if plans change, shown before the resident commits.
class _ConfirmSheet extends StatefulWidget {
  const _ConfirmSheet({
    required this.amenity,
    required this.slot,
    required this.price,
    required this.book,
  });

  final Amenity amenity;
  final Slot slot;
  final int price;
  final Future<Booking> Function(Unit unit, String idempotencyKey) book;

  @override
  State<_ConfirmSheet> createState() => _ConfirmSheetState();
}

class _ConfirmSheetState extends State<_ConfirmSheet> {
  late Unit _unit = widget.slot.freeUnits.first;
  // One key per unit for the life of the sheet, so a retry after a lost reply
  // cannot book twice.
  final _keys = <String, String>{};
  bool _saving = false;
  Object? _error;

  Future<void> _confirm() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.book(
        _unit,
        _keys.putIfAbsent(_unit.unitId, newIdempotencyKey),
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error;
      });
    }
  }

  List<(IconData, String)> _rules(AppLocalizations l10n) {
    final amenity = widget.amenity;
    return [
      (
        Icons.receipt_long_outlined,
        widget.price == 0
            ? l10n.amenitiesRuleNoCharge
            : l10n.amenitiesRulePrice(formatPaise(widget.price)),
      ),
      if (amenity.lateCancelFee > 0)
        (
          Icons.event_busy_outlined,
          l10n.amenitiesRuleCancel(
            amenity.cancelCutoffMinutes,
            formatPaise(amenity.lateCancelFee),
          ),
        ),
      (
        Icons.qr_code_scanner,
        amenity.noShowFee > 0
            ? l10n.amenitiesRuleScanFee(
                amenity.graceMinutes,
                formatPaise(amenity.noShowFee),
              )
            : l10n.amenitiesRuleScan(amenity.graceMinutes),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = _error;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(PavioSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.amenity.name, style: PavioText.body),
            Text(clockTime(widget.slot.startsAt), style: PavioText.display),
            Text(
              l10n.amenitiesUntilDate(
                clockTime(widget.slot.endsAt),
                formatDisplayDate(indiaDay(widget.slot.startsAt)),
              ),
              style: PavioText.body.copyWith(color: PavioColors.ink700),
            ),
            const SizedBox(height: PavioSpacing.s12),
            if (widget.slot.freeUnits.length > 1) ...[
              Wrap(
                spacing: PavioSpacing.s8,
                children: [
                  for (final unit in widget.slot.freeUnits)
                    ChoiceChip(
                      label: Text(unit.label),
                      selected: unit.unitId == _unit.unitId,
                      onSelected: _saving
                          ? null
                          : (_) => setState(() => _unit = unit),
                    ),
                ],
              ),
              const SizedBox(height: PavioSpacing.s12),
            ] else ...[
              Text(_unit.label, style: PavioText.body),
              const SizedBox(height: PavioSpacing.s12),
            ],
            for (final (icon, rule) in _rules(l10n))
              Padding(
                padding: const EdgeInsets.only(bottom: PavioSpacing.s12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, size: 20, color: PavioColors.primary700),
                    const SizedBox(width: PavioSpacing.s12),
                    Expanded(
                      child: Text(
                        rule,
                        style: PavioText.bodySmall.copyWith(
                          color: PavioColors.ink700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (failure != null)
              Padding(
                padding: const EdgeInsets.only(bottom: PavioSpacing.s8),
                child: Text(
                  failure is ApiException
                      ? failure.message
                      : l10n.amenitiesBookFailed,
                  style: PavioText.body.copyWith(
                    color: PavioColors.negativeTextOnTint,
                  ),
                ),
              ),
            PavioPrimaryButton(
              label: widget.price == 0
                  ? l10n.amenitiesBook
                  : l10n.amenitiesBookFor(formatPaise(widget.price)),
              loading: _saving,
              loadingLabel: l10n.amenitiesBooking,
              onPressed: _confirm,
            ),
          ],
        ),
      ),
    );
  }
}
