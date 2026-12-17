import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../../widgets/pavio_menu_row.dart';
import '../auth/auth_repository.dart';
import '../payments/money.dart';
import 'amenities_repository.dart';
import 'scan_screen.dart';
import 'slot_times.dart';
import 'slots_screen.dart';

const _statusLabels = {
  'booked': 'Booked',
  'in_use': 'In use',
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
      final token = await _token();
      final overview = await widget.repository.overview(token);
      final bookings = await widget.repository.bookings(token);
      if (!mounted) return;
      setState(() {
        _overview = overview;
        _bookings = bookings;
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
    // Upcoming first, soonest on top; then what is past, newest on top.
    final current = _bookings.where((b) => b.isCurrent).toList()
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    final past = _bookings.where((b) => !b.isCurrent).toList();
    final canStartSome = current.any((b) => b.canStart);
    final muted = PavioText.bodySmall.copyWith(color: PavioColors.ink500);

    return ListView(
      padding: const EdgeInsets.all(PavioSpacing.s16),
      children: [
        if (_error != null) Text(_error!, style: muted),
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
          Text('Your bookings', style: PavioText.label),
          const SizedBox(height: PavioSpacing.s8),
          for (final booking in current) _bookingCard(booking),
          // Always offered while something is booked: the phone's list may be a few
          // minutes old, and the server decides whether the scan counts.
          if (!canStartSome && current.any((b) => b.status == 'booked'))
            TextButton.icon(
              onPressed: _busy ? null : _scan,
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Scan a machine'),
            ),
          const SizedBox(height: PavioSpacing.s16),
        ],
        if (overview.amenities.isNotEmpty) ...[
          Text('Book', style: PavioText.label),
          const SizedBox(height: PavioSpacing.s8),
          PavioMenuGroupCard(
            children: [
              for (final amenity in overview.amenities)
                // A tile needs its own Material for its tap ripple to show on the card.
                Material(
                  type: MaterialType.transparency,
                  child: ListTile(
                    title: Text(amenity.name, style: PavioText.body),
                    subtitle: Text(
                      [
                        amenity.price == 0
                            ? 'Free'
                            : '${formatPaise(amenity.price)} a slot',
                        if (amenity.freeLeftThisMonth > 0)
                          '${amenity.freeLeftThisMonth} free left this month',
                        if (amenity.description != null) amenity.description!,
                      ].join(' · '),
                      style: muted,
                    ),
                    enabled: overview.canBook,
                    trailing: overview.canBook
                        ? const Icon(Icons.chevron_right)
                        : null,
                    onTap: () => _open(amenity),
                  ),
                ),
            ],
          ),
          if (overview.creditLimit != null) ...[
            const SizedBox(height: PavioSpacing.s8),
            Text(
              '${formatPaise(overview.creditOwed!)} of your ${formatPaise(overview.creditLimit!)} limit for extras is in use',
              style: muted,
            ),
          ],
          const SizedBox(height: PavioSpacing.s16),
        ] else if (overview.message == null)
          Text('There is nothing to book yet.', style: PavioText.body),
        if (past.isNotEmpty) ...[
          Text('Last 30 days', style: PavioText.label),
          const SizedBox(height: PavioSpacing.s8),
          for (final booking in past) _bookingCard(booking),
        ],
      ],
    );
  }

  Widget _bookingCard(Booking booking) {
    final muted = PavioText.bodySmall.copyWith(color: PavioColors.ink500);
    return Card(
      key: Key('booking-${booking.bookingId}'),
      color: PavioColors.white,
      margin: const EdgeInsets.only(bottom: PavioSpacing.s8),
      child: Padding(
        padding: const EdgeInsets.all(PavioSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${booking.amenityName} · ${booking.unitLabel}',
              style: PavioText.body.copyWith(fontWeight: FontWeight.w600),
            ),
            Text(
              slotWhen(booking.startsAt, booking.endsAt),
              style: PavioText.bodySmall,
            ),
            Text(
              [
                _statusLabels[booking.status] ?? booking.status,
                if (booking.price > 0 && booking.isCurrent)
                  formatPaise(booking.price),
                if (booking.startBy != null)
                  'start by ${clockTime(booking.startBy!)}',
              ].join(' · '),
              style: muted,
            ),
            if (booking.canStart ||
                (booking.status == 'booked' && booking.canCancel))
              // Wraps rather than overflows on a narrow phone or with large text.
              Wrap(
                spacing: PavioSpacing.s8,
                children: [
                  if (booking.canStart)
                    TextButton.icon(
                      onPressed: _busy ? null : _scan,
                      icon: const Icon(Icons.qr_code_scanner),
                      label: const Text('Scan to start'),
                    ),
                  if (booking.canCancel)
                    TextButton(
                      onPressed: _busy ? null : () => _cancel(booking),
                      child: const Text('Cancel'),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
