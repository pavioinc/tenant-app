import '../../core/api_client.dart';
import '../../core/date_utils.dart' show shortDate;

/// One thing used, ordered or credited, beyond rent.
class ChargeItem {
  const ChargeItem({
    required this.description,
    required this.quantity,
    required this.amount,
    required this.serviceDate,
  });

  final String description;
  final num quantity;
  final int amount;
  final String serviceDate;

  factory ChargeItem.fromJson(Map<String, dynamic> json) => ChargeItem(
    description: json['description'] as String,
    quantity: json['quantity'] as num,
    amount: json['amount'] as int,
    serviceDate: shortDate(json['service_date'] as String),
  );
}

/// What will go on the next invoice.
class UnbilledCharges {
  const UnbilledCharges({required this.charges, required this.total});

  final List<ChargeItem> charges;
  final int total;

  factory UnbilledCharges.fromJson(Map<String, dynamic> json) =>
      UnbilledCharges(
        charges: (json['charges'] as List)
            .map((c) => ChargeItem.fromJson(c as Map<String, dynamic>))
            .toList(),
        total: json['unbilled_total'] as int,
      );
}

class InvoiceSummary {
  const InvoiceSummary({
    required this.invoiceId,
    required this.amount,
    required this.dueDate,
    required this.status,
  });

  final String invoiceId;
  final int amount;
  final String dueDate;
  final String status;

  factory InvoiceSummary.fromJson(Map<String, dynamic> json) => InvoiceSummary(
    invoiceId: json['invoice_id'] as String,
    amount: json['amount'] as int,
    dueDate: shortDate(json['due_date'] as String),
    status: json['status'] as String,
  );
}

class InvoiceLine {
  const InvoiceLine({
    required this.description,
    required this.quantity,
    required this.amount,
    required this.charges,
  });

  final String description;
  final num quantity;
  final int amount;

  /// The individual uses behind a grouped line.
  final List<ChargeItem> charges;

  factory InvoiceLine.fromJson(Map<String, dynamic> json) => InvoiceLine(
    description: json['description'] as String,
    quantity: json['quantity'] as num,
    amount: json['amount'] as int,
    charges: (json['charges'] as List? ?? [])
        .map((c) => ChargeItem.fromJson(c as Map<String, dynamic>))
        .toList(),
  );
}

class InvoiceDetail {
  const InvoiceDetail({required this.summary, required this.lines});

  final InvoiceSummary summary;
  final List<InvoiceLine> lines;

  factory InvoiceDetail.fromJson(Map<String, dynamic> json) => InvoiceDetail(
    summary: InvoiceSummary.fromJson(json),
    lines: (json['lines'] as List)
        .map((l) => InvoiceLine.fromJson(l as Map<String, dynamic>))
        .toList(),
  );
}

/// billing-service's resident routes: charges not yet billed, and invoices with their lines.
/// Paying still goes through [PaymentsRepository].
class BillingRepository {
  BillingRepository({ApiClient? apiClient}) : _api = apiClient ?? ApiClient();

  final ApiClient _api;
  static const _base = '/api/billing/v1/tenant/me';

  Future<UnbilledCharges> unbilledCharges(String token) async =>
      UnbilledCharges.fromJson(await _api.get('$_base/charges', token: token));

  Future<List<InvoiceSummary>> invoices(String token) async {
    final body = await _api.get('$_base/invoices', token: token);
    return (body['invoices'] as List)
        .map((i) => InvoiceSummary.fromJson(i as Map<String, dynamic>))
        .toList();
  }

  Future<InvoiceDetail> invoice(String token, String invoiceId) async =>
      InvoiceDetail.fromJson(
        await _api.get('$_base/invoices/$invoiceId', token: token),
      );

  Future<String> invoicePdfUrl(String token, String invoiceId) async =>
      (await _api.get(
            '$_base/invoices/$invoiceId/pdf',
            token: token,
          ))['download_url']
          as String;
}
