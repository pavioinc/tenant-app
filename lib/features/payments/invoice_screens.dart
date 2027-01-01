import 'package:material_ui/material_ui.dart';
import '../../core/api_client.dart';
import '../../core/date_utils.dart';
import '../../core/url_opener.dart';
import '../../l10n/l10n.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import 'billing_repository.dart';
import 'money.dart';
import '../../widgets/pavio_fit.dart';

String _statusLabel(AppLocalizations l10n, String status) => switch (status) {
  'pending' => l10n.paymentsStatusToPay,
  'paid' => l10n.paymentsStatusPaid,
  'failed' => l10n.paymentsFailed,
  'cancelled' => l10n.paymentsStatusCancelled,
  _ => status,
};

/// Loads once and offers a retry; both screens here need nothing more.
class _Loaded<T> extends StatefulWidget {
  const _Loaded({required this.load, required this.builder});

  final Future<T> Function() load;
  final Widget Function(T) builder;

  @override
  State<_Loaded<T>> createState() => _LoadedState<T>();
}

class _LoadedState<T> extends State<_Loaded<T>> {
  late Future<T> _future = widget.load();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          final error = snapshot.error;
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  error is ApiException
                      ? error.message
                      : context.l10n.paymentsLoadError,
                  style: PavioText.body,
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _future = widget.load();
                  }),
                  child: Text(context.l10n.paymentsTryAgain),
                ),
              ],
            ),
          );
        }
        return widget.builder(snapshot.data as T);
      },
    );
  }
}

/// Every recent invoice, paid or not.
class InvoiceListScreen extends StatelessWidget {
  const InvoiceListScreen({
    super.key,
    required this.billing,
    required this.token,
    required this.urlOpener,
  });

  final BillingRepository billing;
  final String token;
  final UrlOpener urlOpener;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: PavioAppBarTitle(context.l10n.paymentsInvoices)),
      body: _Loaded<List<InvoiceSummary>>(
        load: () => billing.invoices(token),
        builder: (invoices) => invoices.isEmpty
            ? Center(
                child: Text(
                  context.l10n.paymentsNoInvoices,
                  style: PavioText.body,
                ),
              )
            : ListView(
                children: [
                  for (final invoice in invoices)
                    ListTile(
                      title: Text(
                        formatPaise(invoice.amount),
                        style: PavioText.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        context.l10n.paymentsDueDateStatus(
                          formatDisplayDate(invoice.dueDate),
                          _statusLabel(context.l10n, invoice.status),
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => InvoiceDetailScreen(
                            billing: billing,
                            token: token,
                            invoiceId: invoice.invoiceId,
                            urlOpener: urlOpener,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

/// One invoice, line by line and down to each use, with its PDF.
class InvoiceDetailScreen extends StatelessWidget {
  const InvoiceDetailScreen({
    super.key,
    required this.billing,
    required this.token,
    required this.invoiceId,
    required this.urlOpener,
  });

  final BillingRepository billing;
  final String token;
  final String invoiceId;
  final UrlOpener urlOpener;

  Widget _row(
    String label,
    int amount, {
    TextStyle? style,
    EdgeInsets padding = const EdgeInsets.only(top: PavioSpacing.s8),
  }) {
    final textStyle = style ?? PavioText.body;
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: textStyle)),
          const SizedBox(width: PavioSpacing.s12),
          Text(
            formatPaise(amount),
            style: textStyle.copyWith(fontFamily: 'Noto Sans Mono'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: PavioAppBarTitle(context.l10n.paymentsInvoice)),
      body: _Loaded<InvoiceDetail>(
        load: () => billing.invoice(token, invoiceId),
        builder: (invoice) => ListView(
          padding: const EdgeInsets.all(PavioSpacing.s24),
          children: [
            Text(
              context.l10n.paymentsDueDateStatus(
                formatDisplayDate(invoice.summary.dueDate),
                _statusLabel(context.l10n, invoice.summary.status),
              ),
              style: PavioText.body.copyWith(color: PavioColors.ink500),
            ),
            const SizedBox(height: PavioSpacing.s12),
            for (final line in invoice.lines) ...[
              _row(withQuantity(line.description, line.quantity), line.amount),
              if (line.charges.length > 1)
                for (final charge in line.charges)
                  _row(
                    '${formatDisplayDate(charge.serviceDate)} · ${charge.description}',
                    charge.amount,
                    style: PavioText.caption,
                    padding: const EdgeInsets.only(
                      top: PavioSpacing.s4,
                      left: PavioSpacing.s12,
                    ),
                  ),
            ],
            const Divider(height: PavioSpacing.s24, color: PavioColors.line),
            _row(
              context.l10n.paymentsTotal,
              invoice.summary.amount,
              style: PavioText.h3,
              padding: EdgeInsets.zero,
            ),
            const SizedBox(height: PavioSpacing.s24),
            _PdfButton(
              billing: billing,
              token: token,
              invoiceId: invoiceId,
              urlOpener: urlOpener,
            ),
          ],
        ),
      ),
    );
  }
}

class _PdfButton extends StatefulWidget {
  const _PdfButton({
    required this.billing,
    required this.token,
    required this.invoiceId,
    required this.urlOpener,
  });

  final BillingRepository billing;
  final String token;
  final String invoiceId;
  final UrlOpener urlOpener;

  @override
  State<_PdfButton> createState() => _PdfButtonState();
}

class _PdfButtonState extends State<_PdfButton> {
  bool _opening = false;

  Future<void> _openPdf() async {
    if (_opening) return;
    setState(() => _opening = true);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      final opened = await widget.urlOpener.open(
        await widget.billing.invoicePdfUrl(widget.token, widget.invoiceId),
      );
      if (!opened) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.paymentsPdfOpenFailed)),
        );
      }
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.paymentsPdfGetFailed)),
      );
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: _opening ? null : _openPdf,
      icon: const Icon(Icons.picture_as_pdf_outlined),
      label: Text(context.l10n.paymentsDownloadPdf),
    );
  }
}
