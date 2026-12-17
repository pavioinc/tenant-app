import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../../widgets/pavio_button.dart';
import '../auth/auth_repository.dart';
import '../payments/money.dart';
import 'amenities_repository.dart';
import 'slot_times.dart';

String _newKey() {
  final random = Random.secure();
  return List.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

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
  String? _error;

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
      if (mounted && date == _date) {
        setState(
          () => _error = error is ApiException
              ? error.message
              : 'Could not load the times. Try again',
        );
      }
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
      ).showSnackBar(const SnackBar(content: Text('Booked')));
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
                    child: ChoiceChip(
                      label: Text(dayLabel(day, now)),
                      selected: day == _date,
                      onSelected: (_) {
                        _date = day;
                        _load();
                      },
                    ),
                  ),
              ],
            ),
          ),
          Expanded(child: _slots()),
        ],
      ),
    );
  }

  Widget _slots() {
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, style: PavioText.body, textAlign: TextAlign.center),
            TextButton(onPressed: _load, child: const Text('Try again')),
          ],
        ),
      );
    }
    final day = _day;
    if (day == null) return const Center(child: CircularProgressIndicator());
    if (day.slots.isEmpty) {
      return Center(child: Text('No times on this day', style: PavioText.body));
    }
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: PavioSpacing.s16),
          child: Text(
            day.price == 0
                ? 'No charge'
                : '${formatPaise(day.price)} a slot, added to your next invoice',
            style: PavioText.bodySmall.copyWith(color: PavioColors.ink500),
          ),
        ),
        for (final slot in day.slots)
          ListTile(
            title: Text(
              timeRange(slot.startsAt, slot.endsAt),
              style: PavioText.body,
            ),
            subtitle: Text(
              slot.mine
                  ? 'Booked by you'
                  : slot.freeUnits.isEmpty
                  ? 'Full'
                  : '${slot.freeUnits.length} free',
              style: PavioText.bodySmall.copyWith(color: PavioColors.ink500),
            ),
            enabled: !slot.mine && slot.freeUnits.isNotEmpty,
            trailing: !slot.mine && slot.freeUnits.isNotEmpty
                ? const Icon(Icons.chevron_right)
                : null,
            onTap: () => _choose(slot, day.price),
          ),
      ],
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
  String? _error;

  Future<void> _confirm() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.book(_unit, _keys.putIfAbsent(_unit.unitId, _newKey));
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error is ApiException
            ? error.message
            : 'Could not book. Try again';
      });
    }
  }

  List<String> get _rules {
    final amenity = widget.amenity;
    return [
      widget.price == 0
          ? 'No charge for this slot.'
          : '${formatPaise(widget.price)} goes on your next invoice once you start.',
      if (amenity.lateCancelFee > 0)
        'Free to cancel until ${amenity.cancelCutoffMinutes} minutes before. After that the fee is ${formatPaise(amenity.lateCancelFee)}.',
      'Scan the code on the machine within ${amenity.graceMinutes} minutes of the start, or the slot is released'
          '${amenity.noShowFee > 0 ? ' and a ${formatPaise(amenity.noShowFee)} fee applies' : ''}.',
    ];
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(PavioSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.amenity.name, style: PavioText.h3),
            Text(
              slotWhen(widget.slot.startsAt, widget.slot.endsAt),
              style: PavioText.body,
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
            ] else
              Text(_unit.label, style: PavioText.body),
            for (final rule in _rules)
              Padding(
                padding: const EdgeInsets.only(bottom: PavioSpacing.s8),
                child: Text(
                  rule,
                  style: PavioText.bodySmall.copyWith(
                    color: PavioColors.ink700,
                  ),
                ),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: PavioSpacing.s8),
                child: Text(
                  _error!,
                  style: PavioText.body.copyWith(
                    color: PavioColors.negativeTextOnTint,
                  ),
                ),
              ),
            PavioPrimaryButton(
              label: widget.price == 0
                  ? 'Book'
                  : 'Book for ${formatPaise(widget.price)}',
              loading: _saving,
              loadingLabel: 'Booking…',
              onPressed: _confirm,
            ),
          ],
        ),
      ),
    );
  }
}
