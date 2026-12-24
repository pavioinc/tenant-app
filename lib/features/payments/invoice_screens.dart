import 'package:material_ui/material_ui.dart';
import '../../core/api_client.dart';
import '../../core/date_utils.dart';
import '../../core/url_opener.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import 'billing_repository.dart';
import 'money.dart';

const _statusLabels = {
  'pending': 'To pay',
  'paid': 'Paid',
  'failed': 'Payment failed',
  'cancelled': 'Cancelled',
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
                      : 'Could not load — try again',
                  style: PavioText.body,
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _future = widget.load();
                  }),
                  child: const Text('Try again'),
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
      appBar: AppBar(title: const Text('Invoices')),
      body: _Loaded<List<InvoiceSummary>>(
        load: () => billing.invoices(token),
        builder: (invoices) => invoices.isEmpty
            ? Center(child: Text('No invoices yet', style: PavioText.body))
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
                        'Due ${formatDisplayDate(invoice.dueDate)} · ${_statusLabels[invoice.status] ?? invoice.status}',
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

  Future<void> _openPdf(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final opened = await urlOpener.open(
        await billing.invoicePdfUrl(token, invoiceId),
      );
      if (!opened) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Could not open the PDF')),
        );
      }
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not get the PDF — try again')),
      );
    }
  }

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
      appBar: AppBar(title: const Text('Invoice')),
      body: _Loaded<InvoiceDetail>(
        load: () => billing.invoice(token, invoiceId),
        builder: (invoice) => ListView(
          padding: const EdgeInsets.all(PavioSpacing.s24),
          children: [
            Text(
              'Due ${formatDisplayDate(invoice.summary.dueDate)} · ${_statusLabels[invoice.summary.status] ?? invoice.summary.status}',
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
              'Total',
              invoice.summary.amount,
              style: PavioText.h3,
              padding: EdgeInsets.zero,
            ),
            const SizedBox(height: PavioSpacing.s24),
            OutlinedButton.icon(
              onPressed: () => _openPdf(context),
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: const Text('Download PDF'),
            ),
          ],
        ),
      ),
    );
  }
}
