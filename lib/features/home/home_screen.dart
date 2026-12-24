import 'dart:async';
import 'dart:developer' as developer;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../../core/cache_store.dart';
import '../../core/date_utils.dart';
import '../../core/remembered.dart';
import '../../core/session_store.dart';
import '../../l10n/l10n.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../../widgets/pavio_menu_row.dart';
import '../amenities/amenities_repository.dart';
import '../amenities/amenities_screen.dart';
import '../amenities/slot_times.dart';
import '../auth/auth_repository.dart';
import '../auth/login_screen.dart';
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
List<LockedArea> _lockedAreas(AppLocalizations l10n) => [
  (icon: Icons.contacts_outlined, label: l10n.homeContacts),
  (icon: Icons.description_outlined, label: l10n.homeDocuments),
  (icon: Icons.person_add_alt_outlined, label: l10n.homeGuests),
  (icon: Icons.build_outlined, label: l10n.complaintsTitle),
  (icon: Icons.home_work_outlined, label: l10n.homeLease),
  (icon: Icons.directions_car_outlined, label: l10n.vehiclesTitle),
  (icon: Icons.receipt_long_outlined, label: l10n.homePayments),
];

/// Renter's home. For a connected renter it answers, in order: do I owe anything, is
/// anything waiting on me, what is coming up, and where is everything else. An
/// unconnected renter (signed up but not yet added by a property manager, see
/// auth_repository.dart) sees a single "Almost there" card instead; a silent connection
/// check runs on load so a renter who was linked while the app was closed sees it at once.
///
/// Each service loads on its own. One that is slow or down leaves its own part out, except
/// rent, which says so rather than look paid.
///
/// What each service last said is kept on the phone (see core/remembered.dart). Home
/// draws that copy at once and replaces it as the fresh answers arrive. It asks again
/// when the resident comes back to the app, and after leaving a screen asks only for what
/// that screen can have changed.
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
    this.cacheStore,
    this.refreshAfter = const Duration(minutes: 1),
    this.clock = DateTime.now,
  });

  final AuthRepository? authRepository;
  final PaymentsRepository? paymentsRepository;
  final ComplaintsRepository? complaintsRepository;
  final RentalRepository? rentalRepository;
  final DocumentsRepository? documentsRepository;
  final AmenitiesRepository? amenitiesRepository;
  final FoodRepository? foodRepository;
  final CacheStore? cacheStore;

  /// Coming back to the app sooner than this after the last refresh does not ask again.
  final Duration refreshAfter;
  final DateTime Function() clock;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

String _firstName(String? fullName) {
  if (fullName == null || fullName.trim().isEmpty) return '…';
  return fullName.trim().split(RegExp(r'\s+')).first;
}

/// The parts of Home that are asked for separately.
enum _Section {
  invoices,
  complaints,
  rental,
  documents,
  food,
  amenities,
  bookings,
  orders,
}

const _everything = {..._Section.values};

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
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

  /// The last request for rent failed. With no [_invoices] there has never been an answer.
  bool _invoicesFailed = false;

  /// Set while [_invoices] is the copy kept on the phone, not today's answer.
  DateTime? _invoicesSavedAt;
  int? _openComplaints;
  RentalInfo? _rental;
  int? _documentCount;
  FoodOverview? _foodOverview;
  AmenityOverview? _amenityOverview;
  List<Booking> _bookings = const [];
  List<ServiceOrder> _orders = const [];

  final _following = <_Section, StreamSubscription<void>>{};

  /// When Home last asked the server, to leave the app alone if it was only just asked.
  DateTime? _askedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // The saved session says who this is and whether they are connected, with no
    // network, so Home has its own face to show at once whatever state the token is in.
    // Getting a token that works is each part's own business (see [_token]).
    _auth
        .storedSession()
        .then((session) {
          if (!mounted) return;
          setState(() {
            _user = session?.user;
            _sessionRead = true;
          });
          if (session == null) {
            // Home is only opened for a signed-in resident, so none now means the
            // session ended in the meantime (something else asked for a token and was
            // refused).
            _signedOut();
            return;
          }
          if (session.user.connected) {
            _refresh(_token(), _everything);
          } else {
            _checkConnection(silent: true);
          }
        })
        // Storage that cannot be read: nothing to show but the unconnected face, same
        // as before anyone has signed in. Pull-to-refresh gives a way to recover.
        .catchError((_) {
          if (mounted) setState(() => _sessionRead = true);
        });
  }

  bool _leaving = false;

  /// A token that works. Renewing it needs the network, so this can fail for the same
  /// reasons any request can; that is each part's failure to show, not a reason to leave.
  /// It leaves for sign-in only when the session has ended: the server refused the
  /// refresh token, which [AuthRepository.currentSession] reports as no session.
  Future<String> _token() async {
    final session = await _auth.currentSession();
    if (session == null) {
      _signedOut();
      throw StateError('the session has ended');
    }
    return session.accessToken;
  }

  void _signedOut() {
    if (_leaving || !mounted) return;
    _leaving = true;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(authRepository: _auth),
      ),
      (_) => false,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final following in _following.values) {
      following.cancel();
    }
    super.dispose();
  }

  /// The backend never pushes a change, so coming back to the app is when Home asks:
  /// whether a manager has added this resident yet, or what rent and meals now say.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    final asked = _askedAt;
    if (asked != null &&
        DateTime.now().difference(asked) < widget.refreshAfter) {
      return;
    }
    if (_user == null) return;
    if (_user!.connected) {
      _reload();
    } else {
      _checkConnection(silent: true);
    }
  }

  Future<void> _checkConnection({bool silent = false}) async {
    if (_checkingConnection) return;
    _askedAt = DateTime.now();
    setState(() => _checkingConnection = true);
    try {
      final session = await _auth.refreshConnectionStatus();
      if (!mounted) return;
      setState(() => _user = session.user);
      if (session.user.connected) {
        _refresh(Future.value(session.accessToken), _everything);
      }
      if (!silent && session.user.connected) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.homeConnected)));
      } else if (!silent) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.homeNotConnectedYet)),
        );
      }
    } catch (_) {
      if (!silent && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.homeConnectionCheckFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _checkingConnection = false);
    }
  }

  /// Asks for [sections], drawing the copy kept on the phone first if there is one.
  void _refresh(Future<String> token, Set<_Section> sections) {
    // Each part awaits it and reports its own failure; this keeps one that nobody got to
    // (every part was replaced meanwhile) from being reported as unhandled.
    token.ignore();
    final user = _user;
    if (user == null) return;
    _askedAt = DateTime.now();
    final memory = Memory(
      widget.cacheStore ?? const SharedPreferencesCacheStore(),
      user.userId,
    );
    for (final section in sections) {
      switch (section) {
        case _Section.invoices:
          // Asking again clears an earlier failure, so "Try again" reads as trying.
          if (_invoicesFailed) setState(() => _invoicesFailed = false);
          _follow(
            section,
            _payments.watchInvoices(token, memory),
            (invoices) => _invoices = invoices,
          );
        case _Section.complaints:
          _follow(
            section,
            _complaints.watchList(token, memory),
            (complaints) => _openComplaints = complaints
                .where((c) => c.status != 'resolved')
                .length,
          );
        case _Section.rental:
          _follow(
            section,
            _rentals.watch(token, memory),
            (rental) => _rental = rental,
          );
        case _Section.documents:
          _follow(
            section,
            _documents.watchList(token, memory),
            (docs) => _documentCount = docs.length,
          );
        case _Section.food:
          _follow(
            section,
            _food.watchOverview(token, memory),
            (food) => _foodOverview = food,
          );
        case _Section.amenities:
          _follow(
            section,
            _amenities.watchOverview(token, memory),
            (overview) => _amenityOverview = overview,
          );
        case _Section.bookings:
          _follow(
            section,
            _amenities.watchBookings(token, memory),
            (bookings) => _bookings = bookings,
          );
        case _Section.orders:
          _follow(
            section,
            _amenities.watchOrders(token, memory),
            (orders) => _orders = orders,
          );
      }
    }
  }

  /// Keeps what [stream] says. A newer request for the same part replaces an older one, so
  /// a slow answer can never overwrite a fresher one.
  ///
  /// Non-fatal: what cannot be fetched keeps what it showed before, or stays blank. Only
  /// rent says so.
  void _follow<T>(
    _Section section,
    Stream<Remembered<T>> stream,
    void Function(T) keep,
  ) {
    _following[section]?.cancel();
    final clock = Stopwatch()..start();
    _following[section] = stream.listen(
      (answer) {
        _logTime(section, answer.fromSaved ? 'saved copy' : 'fresh', clock);
        if (!mounted) return;
        setState(() {
          keep(answer.value);
          if (section == _Section.invoices) {
            _invoicesSavedAt = answer.fromSaved ? answer.savedAt : null;
            _invoicesFailed = false;
          }
        });
      },
      onError: (Object _) {
        _logTime(section, 'failed', clock);
        if (mounted && section == _Section.invoices) {
          setState(() => _invoicesFailed = true);
        }
      },
    );
  }

  /// How long each part took, for `flutter logs` or DevTools while measuring on a phone.
  void _logTime(_Section section, String what, Stopwatch clock) =>
      developer.log(
        '${section.name}: $what after ${clock.elapsedMilliseconds} ms',
        name: 'pavio.home',
      );

  /// Asks again for [sections], or for everything.
  void _reload([Set<_Section> sections = _everything]) =>
      _refresh(_token(), sections);

  /// Opens a destination, then asks again for [refresh]: what that screen can have
  /// changed. Paying, booking or skipping there changes what Home should say; looking at
  /// Guests does not.
  Future<void> _open(Widget screen, {Set<_Section> refresh = const {}}) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => screen));
    if (mounted && (_user?.connected ?? false) && refresh.isNotEmpty) {
      _reload(refresh);
    }
  }

  // Food and amenities can charge the resident, so rent is asked again after them too.
  void _openPayments() => _open(
    PaymentsScreen(authRepository: _auth),
    refresh: {_Section.invoices},
  );
  void _openLease() => _open(
    LeaseScreen(authRepository: _auth),
    refresh: {_Section.rental, _Section.documents},
  );
  void _openUserMenu() => _open(UserScreen(authRepository: _auth));
  void _openFood() => _open(
    FoodScreen(auth: _auth, repository: _food, clock: widget.clock),
    refresh: {_Section.food, _Section.invoices},
  );
  void _openAmenities() => _open(
    AmenitiesScreen(auth: _auth, repository: _amenities),
    refresh: {
      _Section.amenities,
      _Section.bookings,
      _Section.orders,
      _Section.invoices,
    },
  );

  /// True where there is something to book or ask for, or something still under way.
  /// After a plan lapses nothing new can be booked, but a booking already made can still
  /// be cancelled, and things already handed over still collected.
  bool get _hasAmenities =>
      (_amenityOverview?.amenities.isNotEmpty ?? false) ||
      (_amenityOverview?.services.isNotEmpty ?? false) ||
      _bookings.any((b) => b.isCurrent) ||
      _orders.any((o) => o.needsAttention);

  List<Widget> _notices(DateTime now) {
    final l10n = context.l10n;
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
            text: l10n.homeReadyToCollect(order.amenityName),
            onTap: _openAmenities,
          )
        else if (order.status == 'requested' && order.dropOffDate == today)
          HomeNotice(
            icon: Icons.local_laundry_service_outlined,
            text: l10n.homeDropOffToday(order.amenityName),
            onTap: _openAmenities,
          ),
      if (agreement?.status == 'draft')
        HomeNotice(
          icon: Icons.draw_outlined,
          text: l10n.homeLeaseAwaitingSignature,
          onTap: _openLease,
        )
      else if (agreement?.status == 'signed' &&
          daysLeft != null &&
          daysLeft >= 0 &&
          daysLeft <= 45)
        HomeNotice(
          icon: Icons.event_outlined,
          text: daysLeft == 0
              ? l10n.homeLeaseEndsToday
              : l10n.homeLeaseEndsInDays(daysLeft),
          onTap: _openLease,
        ),
    ];
  }

  String? get _maintenanceStatus {
    final open = _openComplaints;
    if (open == null) return null;
    return open == 0
        ? context.l10n.homeNoOpenRequests
        : context.l10n.homeOpenRequests(open);
  }

  String? get _leaseStatus {
    final agreement = _rental?.agreement;
    if (agreement == null) return null;
    final l10n = context.l10n;
    final status = switch (agreement.status) {
      'draft' => l10n.homeLeaseDraft,
      'signed' => l10n.homeLeaseSigned,
      'terminated' => l10n.homeLeaseTerminated,
      final other => other[0].toUpperCase() + other.substring(1),
    };
    final end = agreement.endDate;
    return end == null
        ? status
        : l10n.homeLeaseStatusEnds(status, formatDisplayDate(end));
  }

  String? get _documentsStatus {
    final count = _documentCount;
    if (count == null) return null;
    return count == 0
        ? context.l10n.homeNoFiles
        : context.l10n.homeFileCount(count);
  }

  String? get _amenitiesStatus {
    final names = [
      ...?_amenityOverview?.amenities.map((a) => a.name),
      ...?_amenityOverview?.services.map((s) => s.name),
    ];
    return names.isEmpty ? null : names.join(', ');
  }

  List<Widget> _connectedBody(DateTime now) {
    final l10n = context.l10n;
    final food = _foodOverview;
    final hasFood = food?.available ?? false;
    final hasAmenities = _hasAmenities;
    final notices = _notices(now);
    final agenda = buildAgenda(
      now: now,
      food: food,
      bookings: _bookings,
      orders: _orders,
      l10n: l10n,
    );
    return [
      if (notices.isNotEmpty) ...[
        ...notices,
        const SizedBox(height: PavioSpacing.s16),
      ],
      if (agenda.isNotEmpty) ...[
        _Heading(l10n.homeComingUp),
        DayLine(
          items: agenda,
          now: now,
          onTap: (item) =>
              item.kind == AgendaKind.meal ? _openFood() : _openAmenities(),
        ),
        const SizedBox(height: PavioSpacing.s24),
      ],
      _Heading(l10n.homeYourStay),
      PavioMenuGroupCard(
        children: [
          StayRow(
            icon: Icons.receipt_long_outlined,
            label: l10n.homePayments,
            status: l10n.homeBillsAndReceipts,
            onTap: _openPayments,
          ),
          if (hasFood)
            StayRow(
              icon: Icons.restaurant_outlined,
              label: l10n.homeFood,
              status: food?.plan?.name ?? l10n.homeMenuAndPlans,
              onTap: _openFood,
            ),
          if (hasAmenities)
            StayRow(
              icon: Icons.local_laundry_service_outlined,
              label: l10n.homeAmenities,
              status: _amenitiesStatus,
              onTap: _openAmenities,
            ),
          StayRow(
            icon: Icons.build_outlined,
            label: l10n.complaintsTitle,
            status: _maintenanceStatus,
            onTap: () => _open(
              ComplaintsScreen(authRepository: _auth),
              refresh: {_Section.complaints},
            ),
          ),
          StayRow(
            icon: Icons.home_work_outlined,
            label: l10n.homeLease,
            status: _leaseStatus,
            onTap: _openLease,
          ),
          StayRow(
            icon: Icons.description_outlined,
            label: l10n.homeDocuments,
            status: _documentsStatus,
            onTap: () => _open(
              DocumentsScreen(authRepository: _auth),
              refresh: {_Section.documents},
            ),
          ),
        ],
      ),
      const SizedBox(height: PavioSpacing.s8),
      ShortcutRow(
        shortcuts: [
          (
            icon: Icons.person_add_alt_outlined,
            label: l10n.homeGuests,
            onTap: () => _open(GuestsScreen(authRepository: _auth)),
          ),
          (
            icon: Icons.directions_car_outlined,
            label: l10n.vehiclesTitle,
            onTap: () => _open(VehiclesScreen(authRepository: _auth)),
          ),
          (
            icon: Icons.contacts_outlined,
            label: l10n.homeContacts,
            onTap: () => _open(ContactsScreen(authRepository: _auth)),
          ),
          (
            icon: Icons.person_outline,
            label: l10n.homeYourAccount,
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
                              savedAt: _invoicesSavedAt,
                              now: now,
                              onPay: _openPayments,
                              onRetry: () => _reload({_Section.invoices}),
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
                              locked: _lockedAreas(context.l10n),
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
