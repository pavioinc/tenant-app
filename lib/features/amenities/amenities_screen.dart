import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../core/api_client.dart';
import '../../core/date_utils.dart';
import '../../l10n/l10n.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../auth/auth_repository.dart';
import '../payments/money.dart';
import 'amenities_repository.dart';
import 'booking_pass.dart';
import 'code_screen.dart';
import 'day_strip.dart';
import 'order_card.dart';
import 'report_dialog.dart';
import 'scan_screen.dart';
import 'service_request_sheet.dart';
import 'slot_times.dart';
import 'slots_screen.dart';
import '../../widgets/pavio_fit.dart';

/// A past booking's status in words; one this app does not know is shown as it came.
String _statusLabel(AppLocalizations l10n, String status) => switch (status) {
  'completed' => l10n.amenitiesStatusUsed,
  'cancelled' => l10n.amenitiesCancelled,
  'late_cancelled' => l10n.amenitiesStatusCancelledLate,
  'no_show' => l10n.amenitiesStatusMissed,
  _ => status,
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
  List<ServiceOrder> _orders = [];
  // The failure itself: its words are chosen when drawn, in the language of the moment.
  Object? _error;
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
      final orders = await widget.repository.orders(token);
      if (!mounted) return;
      setState(() {
        _overview = overview;
        _bookings = bookings;
        _orders = orders;
        _error = null;
      });
      await _loadToday(token, overview.amenities);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error);
    }
  }

  String _loadError(Object error) =>
      error is ApiException ? error.message : context.l10n.amenitiesLoadFailed;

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
              : context.l10n.amenitiesActionFailed,
        );
      }
    }
    await _load();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _scan() async {
    final code = await widget.scanner(context);
    if (code == null || !mounted) return;
    final l10n = context.l10n;
    await _act((token) async {
      final booking = await widget.repository.scanMachine(token, code);
      return l10n.amenitiesStartedOn(booking.unitLabel);
    });
  }

  Future<void> _cancel(Booking booking) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(context.l10n.amenitiesCancelBookingTitle),
        content: Text(
          booking.cancelFee > 0
              ? context.l10n.amenitiesLateCancelBody(
                  formatPaise(booking.cancelFee),
                )
              : context.l10n.amenitiesNoCharge,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.amenitiesKeepIt),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.amenitiesCancelBooking),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final l10n = context.l10n;
    await _act((token) async {
      await widget.repository.cancel(token, booking.bookingId);
      return l10n.amenitiesBookingCancelled;
    });
  }

  Future<void> _cancelOrder(ServiceOrder order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(context.l10n.amenitiesCancelRequestTitle),
        content: Text(context.l10n.amenitiesNoCharge),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.amenitiesKeepIt),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.amenitiesCancelRequest),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final l10n = context.l10n;
    await _act((token) async {
      await widget.repository.cancelOrder(token, order.orderId);
      return l10n.amenitiesRequestCancelled;
    });
  }

  Future<void> _report(ServiceOrder order) async {
    final message = await askWhatIsWrong(context);
    if (message == null || !mounted) return;
    final l10n = context.l10n;
    await _act((token) async {
      await widget.repository.reportOrder(token, order.orderId, message);
      return l10n.amenitiesReportSent;
    });
  }

  Future<void> _ask(Service service) async {
    final asked = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ServiceRequestSheet(
        auth: widget.auth,
        repository: widget.repository,
        service: service,
        clock: widget.clock,
      ),
    );
    if (!mounted) return;
    if (asked == true) _say(context.l10n.amenitiesAsked);
    await _load();
  }

  Future<void> _showCode() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => CodeScreen(
          auth: widget.auth,
          repository: widget.repository,
          clock: widget.clock,
        ),
      ),
    );
    // Something may have been handed over while it was up.
    if (mounted) await _load();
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
      appBar: AppBar(title: PavioAppBarTitle(context.l10n.amenitiesTitle)),
      body: RefreshIndicator(onRefresh: _load, child: _body()),
    );
  }

  Widget _body() {
    final l10n = context.l10n;
    final overview = _overview;
    if (overview == null) {
      return ListView(
        padding: const EdgeInsets.all(PavioSpacing.s24),
        children: [
          if (_error == null)
            const Center(child: CircularProgressIndicator())
          else ...[
            Text(
              _loadError(_error!),
              style: PavioText.body,
              textAlign: TextAlign.center,
            ),
            TextButton(onPressed: _load, child: Text(l10n.amenitiesTryAgain)),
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
    final orders = _orders.where((o) => o.needsAttention).toList();
    final oldOrders = _orders.where((o) => !o.needsAttention).toList();
    final laundry = <Widget>[
      if (orders.isNotEmpty || overview.services.isNotEmpty) ...[
        Text(l10n.amenitiesLaundryHeading, style: PavioText.h3),
        const SizedBox(height: PavioSpacing.s12),
        for (final order in orders)
          OrderCard(
            order: order,
            now: now,
            onCancel: _busy ? null : () => _cancelOrder(order),
            onReport: _busy ? null : () => _report(order),
          ),
        if (orders.any((o) => o.isOpen)) ...[
          // Elevated, so it takes the app's button shape and height from the theme.
          ElevatedButton.icon(
            onPressed: _showCode,
            icon: const Icon(Icons.qr_code_2),
            label: Text(l10n.amenitiesShowMyCode),
          ),
          const SizedBox(height: PavioSpacing.s12),
        ],
        for (final service in overview.services)
          _serviceCard(service, overview.canBook),
        const SizedBox(height: PavioSpacing.s12),
      ],
    ];
    // With something on the go, it comes before the things that could be booked.
    final laundryFirst = orders.any((o) => o.isOpen || o.canReport);

    return ListView(
      padding: const EdgeInsets.all(PavioSpacing.s16),
      children: [
        if (_error != null) Text(_loadError(_error!), style: _muted),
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
        if (laundryFirst) ...laundry,
        if (overview.amenities.isNotEmpty) ...[
          Text(l10n.amenitiesBookTimeHeading, style: PavioText.h3),
          const SizedBox(height: PavioSpacing.s12),
          for (final amenity in overview.amenities)
            _amenityCard(amenity, overview.canBook),
        ],
        if (!laundryFirst) ...laundry,
        if (overview.amenities.isEmpty &&
            laundry.isEmpty &&
            overview.message == null)
          Text(l10n.amenitiesNothingToBook, style: PavioText.body),
        if (overview.creditLimit != null &&
            (overview.amenities.isNotEmpty ||
                overview.services.isNotEmpty)) ...[
          const SizedBox(height: PavioSpacing.s8),
          _limit(overview.creditOwed!, overview.creditLimit!),
        ],
        if (past.isNotEmpty || oldOrders.isNotEmpty) ...[
          const SizedBox(height: PavioSpacing.s16),
          // Closed until asked for: the screen is about what happens next.
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(l10n.amenitiesLast30Days, style: PavioText.label),
              children: [
                for (final booking in past) _pastRow(booking),
                for (final order in oldOrders) _pastOrderRow(order),
              ],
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
            child: Text(context.l10n.commonCancel),
          )
        : null,
  );

  Widget _amenityCard(Amenity amenity, bool canBook) {
    final l10n = context.l10n;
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
                      amenity.price == 0
                          ? l10n.amenitiesFree
                          : formatPaise(amenity.price),
                      style: PavioText.h3.copyWith(color: PavioColors.gold800),
                    ),
                  ],
                ),
                if (amenity.description != null)
                  Text(amenity.description!, style: _muted),
                if (amenity.freeLeftThisMonth > 0)
                  Text(
                    l10n.amenitiesFreeLeftThisMonth(amenity.freeLeftThisMonth),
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
                        ? l10n.amenitiesNextFreeToday(clockTime(next.startsAt))
                        : l10n.amenitiesNothingLeftToday,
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

  Widget _serviceCard(Service service, bool canBook) {
    final l10n = context.l10n;
    final radius = BorderRadius.circular(PavioRadius.card);
    final cheapest = service.items.isEmpty
        ? null
        : service.items.reduce((a, b) => a.price <= b.price ? a : b);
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
          onTap: canBook ? () => _ask(service) : null,
          child: Padding(
            padding: const EdgeInsets.all(PavioSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Text(service.name, style: PavioText.h3)),
                    if (cheapest != null)
                      Text(
                        l10n.amenitiesPriceFrom(formatPaise(cheapest.price)),
                        style: PavioText.label.copyWith(
                          color: PavioColors.gold800,
                        ),
                      ),
                  ],
                ),
                if (service.description != null)
                  Text(service.description!, style: _muted),
                Text(
                  l10n.amenitiesReadyAboutAfterDropOff(service.turnaroundHours),
                  style: _muted,
                ),
                const SizedBox(height: PavioSpacing.s8),
                Text(
                  l10n.amenitiesAskForADropOff,
                  style: PavioText.sectionTitle.copyWith(
                    color: canBook
                        ? PavioColors.primary700
                        : PavioColors.ink500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _pastOrderRow(ServiceOrder order) => ListTile(
    contentPadding: EdgeInsets.zero,
    dense: true,
    title: Text(order.amenityName, style: PavioText.bodySmall),
    subtitle: Text(
      '${formatDisplayDate(order.dropOffDate)}'
      '${order.total > 0 ? ', ${formatPaise(order.total)}' : ''}',
      style: _muted,
    ),
    trailing: Text(
      order.status == 'cancelled'
          ? context.l10n.amenitiesCancelled
          : context.l10n.amenitiesCollected,
      style: _muted,
    ),
  );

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
          semanticsLabel: context.l10n.amenitiesLimitSemantics,
        ),
      ),
      const SizedBox(height: PavioSpacing.s8),
      Text(
        context.l10n.amenitiesLimitUsed(formatPaise(owed), formatPaise(limit)),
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
    trailing: Text(_statusLabel(context.l10n, booking.status), style: _muted),
  );
}
