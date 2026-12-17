import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../auth/auth_repository.dart';
import '../payments/money.dart';
import 'amenities_repository.dart';
import 'booking_pass.dart';
import 'day_strip.dart';
import 'scan_screen.dart';
import 'slot_times.dart';
import 'slots_screen.dart';

const _statusLabels = {
  'completed': 'Used',
  'cancelled': 'Cancelled',
  'late_cancelled': 'Cancelled late',
  'no_show': 'Missed',
};

/// Opens the camera and returns what it read, or null if the resident went back.
typedef MachineScanner = Future<String?> Function(BuildContext context);

Future<String?> _cameraScanner(BuildContext context) => Navigator.of(
  context,
).push<String>(MaterialPageRoute(builder: (_) => const ScanScreen()));

/// The resident's bookings, and what they can book.
class AmenitiesScreen extends StatefulWidget {
  const AmenitiesScreen({
    super.key,
    required this.auth,
    required this.repository,
    this.scanner = _cameraScanner,
    this.clock = DateTime.now,
  });

  final AuthRepository auth;
  final AmenitiesRepository repository;
  final MachineScanner scanner;
  final DateTime Function() clock;

  @override
  State<AmenitiesScreen> createState() => _AmenitiesScreenState();
}

class _AmenitiesScreenState extends State<AmenitiesScreen> {
  AmenityOverview? _overview;
  List<Booking> _bookings = [];
  String? _error;
  bool _busy = false;
  // What is left of today for each amenity, filled in after the screen is up.
  Map<String, List<Slot>> _today = {};
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _load();
    // Keeps the countdown on the pass moving.
    _tick = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted && _bookings.any((b) => b.isCurrent)) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _loadToday(String token, List<Amenity> amenities) async {
    final date = indiaDay(widget.clock());
    final entries = await Future.wait(
      amenities.map((amenity) async {
        try {
          final day = await widget.repository.slots(
            token,
            amenity.amenityId,
            date,
          );
          return MapEntry(amenity.amenityId, day.slots);
        } catch (_) {
          // The line is a convenience: without it the amenity can still be opened.
          return null;
        }
      }),
    );
    if (!mounted) return;
    setState(
      () => _today = Map.fromEntries(
        entries.whereType<MapEntry<String, List<Slot>>>(),
      ),
    );
  }

  Future<String> _token() async {
    final session = await widget.auth.currentSession();
    if (session == null) throw StateError('no active session');
    return session.accessToken;
  }

  Future<void> _load() async {
    try {
      final token = await _token();
      final overview = await widget.repository.overview(token);
      final bookings = await widget.repository.bookings(token);
      if (!mounted) return;
      setState(() {
        _overview = overview;
        _bookings = bookings;
        _error = null;
      });
      await _loadToday(token, overview.amenities);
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

  /// Runs one change at a time, then reloads so the list shows what the server holds.
  Future<void> _act(Future<String> Function(String token) action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final done = await action(await _token());
      if (mounted) _say(done);
    } catch (error) {
      if (mounted) {
        _say(
          error is ApiException
              ? error.message
              : 'That did not work. Try again',
        );
      }
    }
    await _load();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _scan() async {
    final code = await widget.scanner(context);
    if (code == null || !mounted) return;
    await _act((token) async {
      final booking = await widget.repository.scanMachine(token, code);
      return 'Started on ${booking.unitLabel}';
    });
  }

  Future<void> _cancel(Booking booking) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel this booking?'),
        content: Text(
          booking.cancelFee > 0
              ? 'It is late to cancel: a ${formatPaise(booking.cancelFee)} fee goes on your next invoice.'
              : 'There is no charge.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep it'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Cancel booking'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _act((token) async {
      await widget.repository.cancel(token, booking.bookingId);
      return 'Booking cancelled';
    });
  }

  Future<void> _open(Amenity amenity) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => SlotsScreen(
          auth: widget.auth,
          repository: widget.repository,
          amenity: amenity,
          clock: widget.clock,
        ),
      ),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Amenities')),
      body: RefreshIndicator(onRefresh: _load, child: _body()),
    );
  }

  Widget _body() {
    final overview = _overview;
    if (overview == null) {
      return ListView(
        padding: const EdgeInsets.all(PavioSpacing.s24),
        children: [
          if (_error == null)
            const Center(child: CircularProgressIndicator())
          else ...[
            Text(_error!, style: PavioText.body, textAlign: TextAlign.center),
            TextButton(onPressed: _load, child: const Text('Try again')),
          ],
        ],
      );
    }
    // What is running or comes next goes on the pass; anything after it is listed below.
    final current = _bookings.where((b) => b.isCurrent).toList()
      ..sort((a, b) {
        if (a.status != b.status) return a.status == 'in_use' ? -1 : 1;
        return a.startsAt.compareTo(b.startsAt);
      });
    final past = _bookings.where((b) => !b.isCurrent).toList();
    final now = widget.clock();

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
        if (current.isNotEmpty) ...[
          BookingPass(
            booking: current.first,
            now: now,
            onScan: _busy ? null : _scan,
            onCancel: _busy ? null : () => _cancel(current.first),
          ),
          for (final booking in current.skip(1)) _later(booking, now),
          const SizedBox(height: PavioSpacing.s24),
        ],
        if (overview.amenities.isNotEmpty) ...[
          Text('Book a time', style: PavioText.h3),
          const SizedBox(height: PavioSpacing.s12),
          for (final amenity in overview.amenities)
            _amenityCard(amenity, overview.canBook),
          if (overview.creditLimit != null) ...[
            const SizedBox(height: PavioSpacing.s8),
            _limit(overview.creditOwed!, overview.creditLimit!),
          ],
        ] else if (overview.message == null)
          Text('There is nothing to book yet.', style: PavioText.body),
        if (past.isNotEmpty) ...[
          const SizedBox(height: PavioSpacing.s16),
          // Closed until asked for: the screen is about what happens next.
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text('Last 30 days', style: PavioText.label),
              children: [for (final booking in past) _pastRow(booking)],
            ),
          ),
        ],
      ],
    );
  }

  TextStyle get _muted =>
      PavioText.bodySmall.copyWith(color: PavioColors.ink500);

  Widget _later(Booking booking, DateTime now) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(
      '${dayLabel(indiaDay(booking.startsAt), now)}, ${clockTime(booking.startsAt)}',
      style: PavioText.sectionTitle,
    ),
    subtitle: Text(
      '${booking.amenityName}, ${booking.unitLabel}',
      style: _muted,
    ),
    trailing: booking.status == 'booked' && booking.canCancel
        ? TextButton(
            onPressed: _busy ? null : () => _cancel(booking),
            child: const Text('Cancel'),
          )
        : null,
  );

  Widget _amenityCard(Amenity amenity, bool canBook) {
    final slots = _today[amenity.amenityId];
    Slot? next;
    for (final slot in slots ?? const <Slot>[]) {
      if (!slot.mine && slot.freeUnits.isNotEmpty) {
        next = slot;
        break;
      }
    }
    final radius = BorderRadius.circular(PavioRadius.card);
    return Padding(
      padding: const EdgeInsets.only(bottom: PavioSpacing.s12),
      child: Material(
        color: PavioColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: const BorderSide(color: PavioColors.line),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: canBook ? () => _open(amenity) : null,
          child: Padding(
            padding: const EdgeInsets.all(PavioSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Text(amenity.name, style: PavioText.h3)),
                    Text(
                      amenity.price == 0 ? 'Free' : formatPaise(amenity.price),
                      style: PavioText.h3.copyWith(color: PavioColors.gold800),
                    ),
                  ],
                ),
                if (amenity.description != null)
                  Text(amenity.description!, style: _muted),
                if (amenity.freeLeftThisMonth > 0)
                  Text(
                    '${amenity.freeLeftThisMonth} free left this month',
                    style: _muted,
                  ),
                if (slots != null && slots.isNotEmpty) ...[
                  const SizedBox(height: PavioSpacing.s12),
                  DayStrip(slots: slots),
                ],
                if (slots != null) ...[
                  const SizedBox(height: PavioSpacing.s8),
                  Text(
                    next != null
                        ? 'Next free today at ${clockTime(next.startsAt)}'
                        : 'Nothing left today. See the coming days.',
                    style: PavioText.sectionTitle.copyWith(
                      color: canBook
                          ? PavioColors.primary700
                          : PavioColors.ink500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _limit(int owed, int limit) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(PavioRadius.pill),
        child: LinearProgressIndicator(
          value: limit == 0 ? 1 : (owed / limit).clamp(0, 1).toDouble(),
          minHeight: PavioSpacing.s4,
          color: PavioColors.gold700,
          backgroundColor: PavioColors.line,
          semanticsLabel: 'Limit for extras used',
        ),
      ),
      const SizedBox(height: PavioSpacing.s8),
      Text(
        '${formatPaise(owed)} of your ${formatPaise(limit)} limit for extras is in use',
        style: _muted,
      ),
    ],
  );

  Widget _pastRow(Booking booking) => ListTile(
    contentPadding: EdgeInsets.zero,
    dense: true,
    title: Text(
      '${booking.amenityName}, ${booking.unitLabel}',
      style: PavioText.bodySmall,
    ),
    subtitle: Text(slotWhen(booking.startsAt, booking.endsAt), style: _muted),
    trailing: Text(
      _statusLabels[booking.status] ?? booking.status,
      style: _muted,
    ),
  );
}
