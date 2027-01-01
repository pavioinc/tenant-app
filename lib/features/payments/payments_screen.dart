import 'package:material_ui/material_ui.dart';
import '../../core/api_client.dart';
import '../../core/cache_store.dart';
import '../../core/cached_fetch.dart';
import '../../core/date_utils.dart';
import '../../core/razorpay_checkout.dart';
import '../../core/url_opener.dart';
import '../../l10n/l10n.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../../widgets/pavio_section_label.dart';
import '../../widgets/pavio_skeleton.dart';
import '../../widgets/pavio_stale_banner.dart';
import '../auth/auth_repository.dart';
import 'billing_repository.dart';
import 'invoice_screens.dart';
import 'money.dart';
import 'payments_repository.dart';
import '../../widgets/pavio_fit.dart';

/// Indian digit grouping (last 3 digits, then pairs: ₹1,03,000) — the mock's own "₹3,300"
/// needs it and no screen in this app has ever grouped digits at all (every other
/// `_formatInr` prints "₹3300"). No `intl` dependency added for it: this is one small,
/// pure function, not a locale system.
String _formatInr(int amountMinor) {
  final rupees = (amountMinor / 100).round();
  final digits = rupees.toString();
  if (digits.length <= 3) return '₹$digits';
  final lastThree = digits.substring(digits.length - 3);
  final rest = digits.substring(0, digits.length - 3);
  final grouped = StringBuffer();
  for (var i = 0; i < rest.length; i++) {
    final positionFromEnd = rest.length - i;
    grouped.write(rest[i]);
    if (positionFromEnd > 1 && positionFromEnd.isOdd) grouped.write(',');
  }
  return '₹$grouped,$lastThree';
}

/// The month names payment-service writes into a rent payment's title.
const _serverMonths = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// payment-service words these titles itself; anything it words differently shows as sent.
String _paymentTitle(AppLocalizations l10n, String title) {
  if (title == 'Payment') return l10n.paymentsEntryPayment;
  if (title == 'Deposit') return l10n.paymentsEntryDeposit;
  const rentPrefix = 'Rent · ';
  if (title.startsWith(rentPrefix)) {
    final month = _serverMonths.indexOf(title.substring(rentPrefix.length));
    if (month >= 0) return l10n.paymentsEntryRent(fullMonthName(month + 1));
  }
  return title;
}

/// How it was paid, as payment-service names it.
String _methodLabel(AppLocalizations l10n, String method) => switch (method) {
  'Online' => l10n.paymentsMethodOnline,
  'Cash' => l10n.paymentsMethodCash,
  'Bank transfer' => l10n.paymentsMethodBankTransfer,
  _ => method,
};

/// "Paid 5 Aug 2026 · UPI" — the mock's own copy drops the year ("Paid 5 Aug"), but
/// formatDisplayDate's with-year shape is what every other screen in the app already
/// shows a renter, and forking a year-less date formatter for one subtitle would cost
/// more in app-wide consistency than it'd gain in mock fidelity.
String _paymentSubtitle(AppLocalizations l10n, TenantTransaction transaction) {
  final paidOn = l10n.paymentsPaidOn(formatDisplayDate(transaction.date));
  final method = transaction.subtitle;
  return method != null ? '$paidOn · ${_methodLabel(l10n, method)}' : paidOn;
}

/// Below the width the app is designed for.
bool _narrow(BuildContext context) => MediaQuery.sizeOf(context).width < 340;

/// Redesigned (doc option "1c") from a single bordered box stacking a summary, a CTA and
/// a nav row (IA-8) into: a gold hero that's the one place money-colour appears (amount +
/// due date + invoice count, gold only ever meaning "this is what you owe"), a "See the
/// invoices" row promoted out of the summary box, and a Pay button pinned in the thumb
/// zone (TT-5) instead of scrolling away with the rest of the page. ₹ figures now render
/// in Noto Sans Mono, and with real digit grouping — PavioText.mono's own doc comment
/// names "₹ amounts" as exactly what it's for.
class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({
    super.key,
    this.authRepository,
    this.paymentsRepository,
    this.cacheStore,
    this.checkout,
    this.billingRepository,
    this.urlOpener,
  });

  final AuthRepository? authRepository;
  final PaymentsRepository? paymentsRepository;
  final CacheStore? cacheStore;
  final RazorpayCheckout? checkout;
  final BillingRepository? billingRepository;
  final UrlOpener? urlOpener;

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  late final AuthRepository _auth = widget.authRepository ?? AuthRepository();
  late final PaymentsRepository _payments =
      widget.paymentsRepository ?? PaymentsRepository();
  late final CacheStore _cache =
      widget.cacheStore ?? const SharedPreferencesCacheStore();
  late final RazorpayCheckout _checkout =
      widget.checkout ?? RealRazorpayCheckout();
  late final BillingRepository _billing =
      widget.billingRepository ?? BillingRepository();
  late final UrlOpener _urlOpener = widget.urlOpener ?? const RealUrlOpener();

  String? _token;
  String? _residentId;
  List<PendingInvoice> _invoices = [];
  int _totalDue = 0;
  List<TenantTransaction> _transactions = [];
  // The three errors are worded at build time, so they follow a change of language.
  String Function(AppLocalizations)? _transactionsError;
  UnbilledCharges? _unbilled;
  String Function(AppLocalizations)? _unbilledError;
  String? _payingInvoiceId;

  /// An order is being made. Apart from [_payingInvoiceId], which waits on the
  /// checkout to answer, so that a checkout that never does cannot stop paying.
  bool _creatingOrder = false;
  bool _loading = true;
  bool _stale = false;
  DateTime? _lastSyncedAt;
  String Function(AppLocalizations)? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _checkout.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final session = await _auth.currentSession();
      if (session == null) throw StateError('no active session');
      _token = session.accessToken;
      _residentId = session.user.userId;
      final result = await fetchWithCache<PendingInvoices>(
        cache: _cache,
        residentId: _residentId!,
        cacheKey: 'payments_invoices',
        fetchNetwork: () => _payments.pendingInvoices(_token!),
        toJson: (p) => p.toJson(),
        fromJson: (json) =>
            PendingInvoices.fromJson(json as Map<String, dynamic>),
      );
      if (!mounted) return;
      setState(() {
        _invoices = result.data.invoices;
        _totalDue = result.data.totalDue;
        _stale = result.stale;
        _lastSyncedAt = result.lastSyncedAt;
      });
      await Future.wait([_loadTransactions(), _loadUnbilled()]);
    } on ApiException catch (e) {
      setState(() => _error = (_) => e.message);
    } catch (_) {
      setState(() => _error = (l10n) => l10n.paymentsLoadFailed);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Kept separate from _load's try/catch so a failure here (still fairly likely — this
  // is a brand-new endpoint) doesn't take down the invoices list and Pay flow above it,
  // which is the part of this screen that actually matters.
  Future<void> _loadTransactions() async {
    try {
      final result = await fetchWithCache<TenantTransactions>(
        cache: _cache,
        residentId: _residentId!,
        cacheKey: 'payments_transactions',
        fetchNetwork: () => _payments.recentTransactions(_token!),
        toJson: (t) => t.toJson(),
        fromJson: (json) =>
            TenantTransactions.fromJson(json as Map<String, dynamic>),
      );
      if (!mounted) return;
      setState(() {
        _transactions = result.data.transactions;
        _transactionsError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _transactionsError = (l10n) => l10n.paymentsTransactionsFailed,
      );
    }
  }

  // Not cached: a running total that is out of date is worse than none.
  Future<void> _loadUnbilled() async {
    try {
      final result = await _billing.unbilledCharges(_token!);
      if (!mounted) return;
      setState(() {
        _unbilled = result;
        _unbilledError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _unbilled = null;
        _unbilledError = (l10n) => l10n.paymentsUnbilledFailed;
      });
    }
  }

  void _showDetail(String invoiceId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InvoiceDetailScreen(
          billing: _billing,
          token: _token!,
          invoiceId: invoiceId,
          urlOpener: _urlOpener,
        ),
      ),
    );
  }

  void _showAllInvoices() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InvoiceListScreen(
          billing: _billing,
          token: _token!,
          urlOpener: _urlOpener,
        ),
      ),
    );
  }

  Future<void> _pay(PendingInvoice invoice) async {
    if (_token == null || _creatingOrder) return;
    _creatingOrder = true;
    setState(() => _payingInvoiceId = invoice.invoiceId);
    try {
      final idempotencyKey =
          '${invoice.invoiceId}-${DateTime.now().microsecondsSinceEpoch}';
      // A request that is never answered would otherwise leave Pay doing nothing.
      // An order that arrives late is not opened, so nothing is charged for it.
      final order = await _payments
          .createOrder(
            _token!,
            invoiceId: invoice.invoiceId,
            idempotencyKey: idempotencyKey,
          )
          .timeout(const Duration(seconds: 30));
      if (!mounted) return;
      if (order.keyId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.paymentsNotConfigured)),
        );
        setState(() => _payingInvoiceId = null);
        return;
      }
      _checkout.open(
        order: CheckoutOrder(
          keyId: order.keyId!,
          razorpayOrderId: order.razorpayOrderId,
          amountMinorUnits: invoice.amount,
          currency: invoice.currency,
        ),
        name: 'Pavio',
        // Kept in English: Razorpay records it with the payment.
        description: 'Invoice payment',
        onSuccess: () {
          if (!mounted) return;
          setState(() => _payingInvoiceId = null);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.paymentsSubmitted)),
          );
        },
        onError: (message) {
          if (!mounted) return;
          setState(() => _payingInvoiceId = null);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(message)));
        },
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _payingInvoiceId = null);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _payingInvoiceId = null);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.paymentsStartFailed)));
    } finally {
      _creatingOrder = false;
      if (mounted) setState(() {});
    }
  }

  void _showInvoices() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: PavioColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(PavioRadius.bottomSheetTop),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(PavioSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(sheetContext.l10n.paymentsInvoices, style: PavioText.h3),
              const SizedBox(height: PavioSpacing.s16),
              if (_invoices.isEmpty)
                Text(
                  sheetContext.l10n.paymentsNothingRightNow,
                  style: PavioText.body.copyWith(color: PavioColors.ink500),
                )
              else
                ..._invoices.map(
                  (invoice) => Padding(
                    padding: const EdgeInsets.only(bottom: PavioSpacing.s12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _formatInr(invoice.amount),
                                style: PavioText.h3.copyWith(
                                  fontFamily: 'Noto Sans Mono',
                                ),
                              ),
                              const SizedBox(height: PavioSpacing.s4),
                              Text(
                                sheetContext.l10n.paymentsDueDate(
                                  formatDisplayDate(invoice.dueDate),
                                ),
                                style: PavioText.bodySmall.copyWith(
                                  color: PavioColors.ink500,
                                ),
                              ),
                              TextButton(
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                ),
                                onPressed: () {
                                  Navigator.pop(sheetContext);
                                  _showDetail(invoice.invoiceId);
                                },
                                child: Text(
                                  sheetContext.l10n.paymentsSeeDetails,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: PavioSpacing.s8),
                        ConstrainedBox(
                          // Less on a narrow phone, to leave the words beside it whole.
                          constraints: BoxConstraints(
                            maxWidth: _narrow(sheetContext) ? 136 : 160,
                          ),
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(
                                100,
                                PavioSpacing.buttonHeightMobile,
                              ),
                              padding: _narrow(sheetContext)
                                  ? const EdgeInsets.symmetric(
                                      horizontal: PavioSpacing.s12,
                                    )
                                  : null,
                            ),
                            onPressed: () {
                              Navigator.pop(sheetContext);
                              if (_stale) {
                                _load();
                              } else {
                                _pay(invoice);
                              }
                            },
                            child: Text(
                              _stale
                                  ? sheetContext.l10n.paymentsReconnect
                                  : sheetContext.l10n.paymentsPay,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryInvoice = _invoices.isEmpty ? null : _invoices.first;
    final payments = _transactions.where((t) => t.type == 'payment').toList();
    final canPay = _totalDue > 0 && primaryInvoice != null;
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: PavioAppBarTitle(l10n.paymentsTitle)),
      body: SafeArea(
        child: _loading
            ? const _PaymentsLoadingSkeleton()
            : _error != null
            ? _ErrorState(message: _error!(l10n), onRetry: _load)
            : Column(
                children: [
                  if (_stale)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        PavioSpacing.s24,
                        PavioSpacing.s24,
                        PavioSpacing.s24,
                        0,
                      ),
                      child: PavioStaleBanner(
                        lastSyncedAt: _lastSyncedAt,
                        onRetry: _load,
                      ),
                    ),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _load,
                      child: ListView(
                        padding: const EdgeInsets.all(PavioSpacing.s24),
                        children: [
                          if (_totalDue == 0)
                            const _NothingDueCard()
                          else
                            _RentDueHero(
                              totalDue: _totalDue,
                              invoices: _invoices,
                            ),
                          if (_totalDue > 0) ...[
                            const SizedBox(height: PavioSpacing.s16),
                            _SeeInvoicesButton(
                              count: _invoices.length,
                              onTap: _showInvoices,
                            ),
                          ],
                          if (_unbilledError != null) ...[
                            const SizedBox(height: PavioSpacing.s24),
                            Text(
                              _unbilledError!(l10n),
                              style: PavioText.body.copyWith(
                                color: PavioColors.ink500,
                              ),
                            ),
                          ],
                          if (_unbilled?.charges.isNotEmpty ?? false) ...[
                            const SizedBox(height: PavioSpacing.s24),
                            PavioSectionLabel(l10n.paymentsNotYetBilled),
                            const SizedBox(height: PavioSpacing.s12),
                            _UnbilledCard(unbilled: _unbilled!),
                          ],
                          const SizedBox(height: PavioSpacing.s12),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: _showAllInvoices,
                              child: Text(l10n.paymentsAllInvoices),
                            ),
                          ),
                          const SizedBox(height: PavioSpacing.s12),
                          PavioSectionLabel(l10n.paymentsRecent),
                          const SizedBox(height: PavioSpacing.s12),
                          if (_transactionsError != null)
                            Text(
                              _transactionsError!(l10n),
                              style: PavioText.body.copyWith(
                                color: PavioColors.ink500,
                              ),
                            )
                          else if (payments.isEmpty)
                            Text(
                              l10n.paymentsNoActivity,
                              style: PavioText.body.copyWith(
                                color: PavioColors.ink500,
                              ),
                            )
                          else
                            Container(
                              decoration: BoxDecoration(
                                color: PavioColors.white,
                                border: Border.all(color: PavioColors.line),
                                borderRadius: BorderRadius.circular(
                                  PavioRadius.card,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                children: [
                                  for (var i = 0; i < payments.length; i++) ...[
                                    _PaymentRow(transaction: payments[i]),
                                    if (i != payments.length - 1)
                                      const Divider(
                                        height: 1,
                                        indent: 36,
                                        color: PavioColors.line,
                                      ),
                                  ],
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (canPay)
                    _PayBar(
                      label: _stale
                          ? l10n.paymentsReconnect
                          : l10n.paymentsPayAmount(
                              _formatInr(primaryInvoice.amount),
                            ),
                      loading:
                          _creatingOrder ||
                          _payingInvoiceId == primaryInvoice.invoiceId,
                      onPressed: _stale ? _load : () => _pay(primaryInvoice),
                    ),
                ],
              ),
      ),
    );
  }
}

/// Mirrors the loaded body's real shape (doc option "1l") — hero card, "See invoices"
/// button, "Recent payments" section, three list rows — so nothing jumps into place once
/// the fetch resolves, replacing the old `Center(child: CircularProgressIndicator())`.
class _PaymentsLoadingSkeleton extends StatelessWidget {
  const _PaymentsLoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(PavioSpacing.s24),
      children: [
        Container(
          padding: const EdgeInsets.all(PavioSpacing.s20),
          decoration: BoxDecoration(
            color: PavioColors.white,
            border: Border.all(color: PavioColors.line),
            borderRadius: BorderRadius.circular(PavioRadius.card),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PavioSkeleton(width: 64, height: 11),
              SizedBox(height: PavioSpacing.s8),
              PavioSkeleton(width: 140, height: 36),
              SizedBox(height: PavioSpacing.s8),
              PavioSkeleton(width: 120, height: 13),
            ],
          ),
        ),
        const SizedBox(height: PavioSpacing.s16),
        const PavioSkeleton(height: 48, borderRadius: PavioRadius.button),
        const SizedBox(height: PavioSpacing.s24),
        const PavioSkeleton(width: 130, height: 11),
        const SizedBox(height: PavioSpacing.s12),
        for (var i = 0; i < 3; i++) ...[
          if (i > 0) const SizedBox(height: PavioSpacing.s12),
          const PavioSkeletonListTile(),
        ],
      ],
    );
  }
}

class _RentDueHero extends StatelessWidget {
  const _RentDueHero({required this.totalDue, required this.invoices});

  final int totalDue;
  final List<PendingInvoice> invoices;

  @override
  Widget build(BuildContext context) {
    final earliestDue = invoices.isEmpty ? null : invoices.first.dueDate;
    return Container(
      padding: const EdgeInsets.all(PavioSpacing.s20),
      decoration: BoxDecoration(
        color: PavioColors.gold100,
        border: Border.all(color: PavioColors.gold200),
        borderRadius: BorderRadius.circular(PavioRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.paymentsAmountDue,
            style: PavioText.label.copyWith(color: PavioColors.gold800),
          ),
          const SizedBox(height: PavioSpacing.s8),
          Text(
            _formatInr(totalDue),
            style: PavioText.display.copyWith(
              fontFamily: 'Noto Sans Mono',
              color: PavioColors.goldTextOn,
            ),
          ),
          const SizedBox(height: PavioSpacing.s8),
          if (earliestDue != null)
            Text(
              '${formatDueDate(earliestDue)} · ${context.l10n.paymentsInvoiceCount(invoices.length)}',
              style: PavioText.bodySmall.copyWith(color: PavioColors.gold800),
            ),
        ],
      ),
    );
  }
}

class _NothingDueCard extends StatelessWidget {
  const _NothingDueCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(PavioSpacing.s20),
      decoration: BoxDecoration(
        color: PavioColors.white,
        border: Border.all(color: PavioColors.line),
        borderRadius: BorderRadius.circular(PavioRadius.card),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle,
            color: PavioColors.positiveFg,
            size: 28,
          ),
          const SizedBox(width: PavioSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.paymentsNothingToPay, style: PavioText.h3),
                const SizedBox(height: PavioSpacing.s4),
                Text(
                  context.l10n.paymentsCaughtUp,
                  style: PavioText.body.copyWith(color: PavioColors.ink500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Charges since the last invoice, with their running total.
class _UnbilledCard extends StatelessWidget {
  const _UnbilledCard({required this.unbilled});

  final UnbilledCharges unbilled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(PavioSpacing.s16),
      decoration: BoxDecoration(
        color: PavioColors.white,
        border: Border.all(color: PavioColors.line),
        borderRadius: BorderRadius.circular(PavioRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final charge in unbilled.charges)
            Padding(
              padding: const EdgeInsets.only(bottom: PavioSpacing.s12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          withQuantity(charge.description, charge.quantity),
                          style: PavioText.body.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          formatDisplayDate(charge.serviceDate),
                          style: PavioText.caption,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    formatPaise(charge.amount),
                    style: PavioText.mono.copyWith(
                      fontSize: 15,
                      color: PavioColors.ink900,
                    ),
                  ),
                ],
              ),
            ),
          Text(
            // A credit can outlive the stay, when there may be no next invoice.
            unbilled.total < 0
                ? context.l10n.paymentsInCredit(formatPaise(-unbilled.total))
                : context.l10n.paymentsUnbilledTotal(
                    formatPaise(unbilled.total),
                  ),
            style: PavioText.bodySmall.copyWith(color: PavioColors.ink500),
          ),
        ],
      ),
    );
  }
}

class _SeeInvoicesButton extends StatelessWidget {
  const _SeeInvoicesButton({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(PavioRadius.button),
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: PavioSpacing.s8),
        decoration: BoxDecoration(
          border: Border.all(color: PavioColors.primary700, width: 1.5),
          borderRadius: BorderRadius.circular(PavioRadius.button),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.receipt_long_outlined,
              size: 19,
              color: PavioColors.primary700,
            ),
            const SizedBox(width: PavioSpacing.s8),
            Flexible(
              child: Text(
                context.l10n.paymentsSeeInvoices(count),
                textAlign: TextAlign.center,
                style: PavioText.body.copyWith(
                  color: PavioColors.primary700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({required this.transaction});

  final TenantTransaction transaction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: PavioSpacing.s16,
        vertical: 14,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: PavioColors.positiveFg,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: PavioSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _paymentTitle(context.l10n, transaction.title),
                  style: PavioText.body.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  _paymentSubtitle(context.l10n, transaction),
                  style: PavioText.caption,
                ),
              ],
            ),
          ),
          Text(
            _formatInr(transaction.amount),
            style: PavioText.mono.copyWith(
              fontSize: 15,
              color: PavioColors.ink900,
            ),
          ),
        ],
      ),
    );
  }
}

/// Pinned in the thumb zone (TT-5) instead of scrolling away with the rest of the page —
/// a Column+Expanded footer rather than the mock's CSS `position:absolute`, so it can
/// never overlap the last row above it (the same class of bug 1e's redesign caption
/// flags for Maintenance's FAB).
class _PayBar extends StatelessWidget {
  const _PayBar({
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  final String label;
  final bool loading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        PavioSpacing.s24,
        PavioSpacing.s12,
        PavioSpacing.s24,
        PavioSpacing.s24,
      ),
      decoration: const BoxDecoration(
        color: PavioColors.white,
        border: Border(top: BorderSide(color: PavioColors.line)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: PavioColors.gold500,
            foregroundColor: PavioColors.goldTextOn,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(PavioRadius.button),
            ),
          ),
          onPressed: loading ? null : onPressed,
          child: loading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    valueColor: AlwaysStoppedAnimation(PavioColors.goldTextOn),
                  ),
                )
              : Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Noto Sans',
                    fontFamilyFallback: pavioFontFallback,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: PavioColors.goldTextOn,
                  ),
                ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(PavioSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              style: PavioText.body.copyWith(color: PavioColors.ink500),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: PavioSpacing.s16),
            TextButton(
              onPressed: onRetry,
              child: Text(context.l10n.paymentsTryAgain),
            ),
          ],
        ),
      ),
    );
  }
}
