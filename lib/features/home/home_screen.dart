import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/date_utils.dart';
import '../../core/session_store.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../../widgets/pavio_menu_row.dart';
import '../amenities/amenities_repository.dart';
import '../amenities/amenities_screen.dart';
import '../amenities/slot_times.dart';
import '../auth/auth_repository.dart';
import '../complaints/complaints_repository.dart';
import '../complaints/complaints_screen.dart';
import '../contacts/contacts_screen.dart';
import '../documents/documents_repository.dart';
import '../documents/documents_screen.dart';
import '../food/food_repository.dart';
import '../food/food_screen.dart';
import '../guests/guests_screen.dart';
import '../lease/lease_screen.dart';
import '../payments/payments_repository.dart';
import '../payments/payments_screen.dart';
import '../profile/user_screen.dart';
import '../rental/rental_repository.dart';
import '../vehicles/vehicles_screen.dart';
import 'almost_there_card.dart';
import 'home_agenda.dart';
import 'home_header.dart';
import 'home_sections.dart';

/// The areas an unconnected renter sees listed as still locked.
const _lockedAreas = <LockedArea>[
  (icon: Icons.contacts_outlined, label: 'Contacts'),
  (icon: Icons.description_outlined, label: 'Documents'),
  (icon: Icons.person_add_alt_outlined, label: 'Guests'),
  (icon: Icons.build_outlined, label: 'Maintenance'),
  (icon: Icons.home_work_outlined, label: 'Lease'),
  (icon: Icons.directions_car_outlined, label: 'Vehicles'),
  (icon: Icons.receipt_long_outlined, label: 'Payments'),
];

/// Renter's home. For a connected renter it answers, in order: do I owe anything, is
/// anything waiting on me, what is coming up, and where is everything else. An
/// unconnected renter (signed up but not yet added by a property manager, see
/// auth_repository.dart) sees a single "Almost there" card instead; a silent connection
/// check runs on load so a renter who was linked while the app was closed sees it at once.
///
/// Each service loads on its own. One that is slow or down leaves its own part out, except
/// rent, which says so rather than look paid.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.authRepository,
    this.paymentsRepository,
    this.complaintsRepository,
    this.rentalRepository,
    this.documentsRepository,
    this.amenitiesRepository,
    this.foodRepository,
    this.clock = DateTime.now,
  });

  final AuthRepository? authRepository;
  final PaymentsRepository? paymentsRepository;
  final ComplaintsRepository? complaintsRepository;
  final RentalRepository? rentalRepository;
  final DocumentsRepository? documentsRepository;
  final AmenitiesRepository? amenitiesRepository;
  final FoodRepository? foodRepository;
  final DateTime Function() clock;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

String _firstName(String? fullName) {
  if (fullName == null || fullName.trim().isEmpty) return '…';
  return fullName.trim().split(RegExp(r'\s+')).first;
}

class _HomeScreenState extends State<HomeScreen> {
  late final AuthRepository _auth = widget.authRepository ?? AuthRepository();
  late final PaymentsRepository _payments =
      widget.paymentsRepository ?? PaymentsRepository();
  late final ComplaintsRepository _complaints =
      widget.complaintsRepository ?? ComplaintsRepository();
  late final RentalRepository _rentals =
      widget.rentalRepository ?? RentalRepository();
  late final DocumentsRepository _documents =
      widget.documentsRepository ?? DocumentsRepository();
  late final AmenitiesRepository _amenities =
      widget.amenitiesRepository ?? AmenitiesRepository();
  late final FoodRepository _food = widget.foodRepository ?? FoodRepository();

  TenantUser? _user;

  /// Until the stored session has been read, Home does not know which of its two faces
  /// to show, so it shows neither.
  bool _sessionRead = false;
  bool _checkingConnection = false;

  PendingInvoices? _invoices;
  bool _invoicesFailed = false;
  int? _openComplaints;
  RentalInfo? _rental;
  int? _documentCount;
  FoodOverview? _foodOverview;
  AmenityOverview? _amenityOverview;
  List<Booking> _bookings = const [];
  List<ServiceOrder> _orders = const [];

  @override
  void initState() {
    super.initState();
    _auth
        .currentSession()
        .then((session) {
          if (!mounted) return;
          setState(() {
            _user = session?.user;
            _sessionRead = true;
          });
          if (session == null) return;
          if (session.user.connected) {
            _loadSummary(session.accessToken);
          } else {
            _checkConnection(silent: true);
          }
        })
        // currentSession() can now hit the network (proactively refreshing an
        // expiring access token, see auth_repository.dart) and so can fail — e.g. a
        // connectivity hiccup mid-refresh. Swallow it here rather than an unhandled
        // Future rejection; _user just stays null, same degraded-but-safe state as
        // if this hadn't finished yet. Pull-to-refresh (_checkConnection) already has
        // its own error handling and gives the renter a way to recover.
        .catchError((_) {
          if (mounted) setState(() => _sessionRead = true);
        });
  }

  Future<void> _checkConnection({bool silent = false}) async {
    if (_checkingConnection) return;
    setState(() => _checkingConnection = true);
    try {
      final session = await _auth.refreshConnectionStatus();
      if (!mounted) return;
      setState(() => _user = session.user);
      if (session.user.connected) _loadSummary(session.accessToken);
      if (!silent && session.user.connected) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("You're connected to your property!")),
        );
      } else if (!silent) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Not connected yet — check back after your manager adds you.',
            ),
          ),
        );
      }
    } catch (_) {
      if (!silent && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not check connection — try again'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _checkingConnection = false);
    }
  }

  void _loadSummary(String token) {
    _loadInvoices(token);
    _load(() => _complaints.list(token), (complaints) {
      _openComplaints = complaints.where((c) => c.status != 'resolved').length;
    });
    _load(() => _rentals.fetch(token), (rental) => _rental = rental);
    _load(() => _documents.list(token), (docs) => _documentCount = docs.length);
    _load(() => _food.overview(token), (food) => _foodOverview = food);
    _load(() => _amenities.overview(token), (o) => _amenityOverview = o);
    _load(() => _amenities.bookings(token), (b) => _bookings = b);
    _load(() => _amenities.orders(token), (o) => _orders = o);
  }

  /// Non-fatal: what cannot be fetched keeps what it showed before, or stays blank.
  Future<void> _load<T>(
    Future<T> Function() fetch,
    void Function(T) keep,
  ) async {
    try {
      final value = await fetch();
      if (mounted) setState(() => keep(value));
    } catch (_) {}
  }

  Future<void> _loadInvoices(String token) async {
    if (_invoicesFailed) setState(() => _invoicesFailed = false);
    try {
      final invoices = await _payments.pendingInvoices(token);
      if (mounted) setState(() => _invoices = invoices);
    } catch (_) {
      if (mounted) setState(() => _invoicesFailed = true);
    }
  }

  Future<void> _reload() async {
    try {
      final session = await _auth.currentSession();
      if (session != null && mounted) _loadSummary(session.accessToken);
    } catch (_) {}
  }

  /// Opens a destination, then reloads: paying, booking or skipping there changes what
  /// Home should say.
  Future<void> _open(Widget screen) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => screen));
    if (mounted && (_user?.connected ?? false)) await _reload();
  }

  void _openPayments() => _open(PaymentsScreen(authRepository: _auth));
  void _openLease() => _open(LeaseScreen(authRepository: _auth));
  void _openUserMenu() => _open(UserScreen(authRepository: _auth));
  void _openFood() =>
      _open(FoodScreen(auth: _auth, repository: _food, clock: widget.clock));
  void _openAmenities() =>
      _open(AmenitiesScreen(auth: _auth, repository: _amenities));

  /// True where there is something to book or ask for, or something still under way.
  /// After a plan lapses nothing new can be booked, but a booking already made can still
  /// be cancelled, and things already handed over still collected.
  bool get _hasAmenities =>
      (_amenityOverview?.amenities.isNotEmpty ?? false) ||
      (_amenityOverview?.services.isNotEmpty ?? false) ||
      _bookings.any((b) => b.isCurrent) ||
      _orders.any((o) => o.needsAttention);

  List<Widget> _notices(DateTime now) {
    final today = indiaDay(now);
    final agreement = _rental?.agreement;
    final end = agreement?.endDate;
    final daysLeft = end == null
        ? null
        : DateTime.parse(end).difference(DateTime.parse(today)).inDays;
    return [
      for (final order in _orders)
        if (order.status == 'ready')
          HomeNotice(
            icon: Icons.local_laundry_service_outlined,
            text: '${order.amenityName} is ready to collect',
            onTap: _openAmenities,
          )
        else if (order.status == 'requested' && order.dropOffDate == today)
          HomeNotice(
            icon: Icons.local_laundry_service_outlined,
            text: '${order.amenityName}: drop off today',
            onTap: _openAmenities,
          ),
      if (agreement?.status == 'draft')
        HomeNotice(
          icon: Icons.draw_outlined,
          text: 'Your lease is waiting for your signature',
          onTap: _openLease,
        )
      else if (agreement?.status == 'signed' &&
          daysLeft != null &&
          daysLeft >= 0 &&
          daysLeft <= 45)
        HomeNotice(
          icon: Icons.event_outlined,
          text: daysLeft == 0
              ? 'Your lease ends today'
              : 'Your lease ends in $daysLeft day${daysLeft == 1 ? '' : 's'}',
          onTap: _openLease,
        ),
    ];
  }

  String? get _maintenanceStatus {
    final open = _openComplaints;
    if (open == null) return null;
    return open == 0
        ? 'No open requests'
        : '$open open request${open == 1 ? '' : 's'}';
  }

  String? get _leaseStatus {
    final agreement = _rental?.agreement;
    if (agreement == null) return null;
    final status =
        agreement.status[0].toUpperCase() + agreement.status.substring(1);
    final end = agreement.endDate;
    return end == null ? status : '$status, ends ${formatDisplayDate(end)}';
  }

  String? get _documentsStatus {
    final count = _documentCount;
    if (count == null) return null;
    return count == 0 ? 'No files yet' : '$count file${count == 1 ? '' : 's'}';
  }

  String? get _amenitiesStatus {
    final names = [
      ...?_amenityOverview?.amenities.map((a) => a.name),
      ...?_amenityOverview?.services.map((s) => s.name),
    ];
    return names.isEmpty ? null : names.join(', ');
  }

  List<Widget> _connectedBody(DateTime now) {
    final food = _foodOverview;
    final hasFood = food?.available ?? false;
    final hasAmenities = _hasAmenities;
    final notices = _notices(now);
    final agenda = buildAgenda(
      now: now,
      food: food,
      bookings: _bookings,
      orders: _orders,
    );
    return [
      if (notices.isNotEmpty) ...[
        ...notices,
        const SizedBox(height: PavioSpacing.s16),
      ],
      if (agenda.isNotEmpty) ...[
        const _Heading('Coming up'),
        DayLine(
          items: agenda,
          now: now,
          onTap: (item) =>
              item.kind == AgendaKind.meal ? _openFood() : _openAmenities(),
        ),
        const SizedBox(height: PavioSpacing.s24),
      ],
      const _Heading('Your stay'),
      PavioMenuGroupCard(
        children: [
          StayRow(
            icon: Icons.receipt_long_outlined,
            label: 'Payments',
            status: 'Bills and receipts',
            onTap: _openPayments,
          ),
          if (hasFood)
            StayRow(
              icon: Icons.restaurant_outlined,
              label: 'Food',
              status: food?.plan?.name ?? 'Menu and meal plans',
              onTap: _openFood,
            ),
          if (hasAmenities)
            StayRow(
              icon: Icons.local_laundry_service_outlined,
              label: 'Amenities',
              status: _amenitiesStatus,
              onTap: _openAmenities,
            ),
          StayRow(
            icon: Icons.build_outlined,
            label: 'Maintenance',
            status: _maintenanceStatus,
            onTap: () => _open(ComplaintsScreen(authRepository: _auth)),
          ),
          StayRow(
            icon: Icons.home_work_outlined,
            label: 'Lease',
            status: _leaseStatus,
            onTap: _openLease,
          ),
          StayRow(
            icon: Icons.description_outlined,
            label: 'Documents',
            status: _documentsStatus,
            onTap: () => _open(DocumentsScreen(authRepository: _auth)),
          ),
        ],
      ),
      const SizedBox(height: PavioSpacing.s8),
      ShortcutRow(
        shortcuts: [
          (
            icon: Icons.person_add_alt_outlined,
            label: 'Guests',
            onTap: () => _open(GuestsScreen(authRepository: _auth)),
          ),
          (
            icon: Icons.directions_car_outlined,
            label: 'Vehicles',
            onTap: () => _open(VehiclesScreen(authRepository: _auth)),
          ),
          (
            icon: Icons.contacts_outlined,
            label: 'Contacts',
            onTap: () => _open(ContactsScreen(authRepository: _auth)),
          ),
          (
            icon: Icons.person_outline,
            label: 'Your account',
            onTap: _openUserMenu,
          ),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final connected = _user?.connected ?? false;
    final now = widget.clock();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Column(
          children: [
            // Stays put, so scrolled content never runs under the status bar.
            Container(
              height: MediaQuery.paddingOf(context).top,
              color: PavioColors.primary800,
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => _checkConnection(silent: true),
                child: ListView(
                  // Clamped, so pulling down never opens a gap above the header.
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: ClampingScrollPhysics(),
                  ),
                  padding: EdgeInsets.only(
                    bottom:
                        MediaQuery.paddingOf(context).bottom + PavioSpacing.s24,
                  ),
                  children: [
                    HomeHeader(
                      // First name only until connected, when the full account
                      // details are not yet the manager's.
                      name: _firstName(_user?.name),
                      bed: connected ? _rental?.bed : null,
                      onAccount: connected || !_sessionRead
                          ? null
                          : _openUserMenu,
                      child: connected
                          ? RentStatement(
                              invoices: _invoices,
                              failed: _invoicesFailed,
                              now: now,
                              onPay: _openPayments,
                              onRetry: _reload,
                            )
                          : null,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        PavioSpacing.s16,
                        PavioSpacing.s24,
                        PavioSpacing.s16,
                        0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (!_sessionRead)
                            const SizedBox.shrink()
                          else if (!connected)
                            AlmostThereCard(
                              email: _user?.email,
                              checking: _checkingConnection,
                              onCheck: () => _checkConnection(),
                              locked: _lockedAreas,
                            )
                          else
                            ..._connectedBody(now),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: PavioSpacing.s12),
      child: Semantics(header: true, child: Text(text, style: PavioText.h3)),
    );
  }
}
