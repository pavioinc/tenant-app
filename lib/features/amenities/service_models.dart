/// Laundry and ironing: things staff do for a resident, priced item by item.
library;

import '../../l10n/l10n.dart';

class ServiceItem {
  const ServiceItem({
    required this.name,
    required this.unit,
    required this.price,
  });

  final String name;

  /// `piece`, `kg` or `bag`.
  final String unit;
  final int price;

  factory ServiceItem.fromJson(Map<String, dynamic> json) => ServiceItem(
    name: json['name'] as String,
    unit: json['unit'] as String,
    price: json['price'] as int,
  );
}

class Service {
  const Service({
    required this.amenityId,
    required this.name,
    required this.description,
    required this.closesAt,
    required this.weeklyOffDays,
    required this.advanceDays,
    required this.turnaroundHours,
    required this.items,
  });

  final String amenityId;
  final String name;
  final String? description;

  /// The last time of day to drop off, "HH:MM" in India; "24:00" is midnight.
  final String closesAt;

  /// Sunday is 0.
  final List<int> weeklyOffDays;
  final int advanceDays;
  final int turnaroundHours;
  final List<ServiceItem> items;

  factory Service.fromJson(Map<String, dynamic> json) => Service(
    amenityId: json['amenity_id'] as String,
    name: json['name'] as String,
    description: json['description'] as String?,
    closesAt: json['closes_at'] as String,
    weeklyOffDays: (json['weekly_off_days'] as List).cast<int>(),
    advanceDays: json['advance_days'] as int,
    turnaroundHours: json['turnaround_hours'] as int,
    items: (json['items'] as List)
        .map((i) => ServiceItem.fromJson(i as Map<String, dynamic>))
        .toList(),
  );
}

class OrderLine {
  const OrderLine({
    required this.name,
    required this.unit,
    required this.quantity,
    required this.amount,
  });

  final String name;
  final String unit;
  final num quantity;
  final int amount;

  /// "3 × Shirt", "2.5 kg Wash".
  String labelIn(AppLocalizations l10n) => switch (unit) {
    'kg' => l10n.amenitiesLineKg('$quantity', name),
    'bag' when quantity == 1 => l10n.amenitiesLineBag('$quantity', name),
    'bag' => l10n.amenitiesLineBags('$quantity', name),
    _ => '$quantity × $name',
  };

  factory OrderLine.fromJson(Map<String, dynamic> json) => OrderLine(
    name: json['name'] as String,
    unit: json['unit'] as String,
    quantity: json['quantity'] as num,
    amount: json['amount'] as int,
  );
}

class OrderReport {
  const OrderReport({
    required this.message,
    required this.status,
    required this.resolutionNote,
    required this.creditAmount,
  });

  final String message;
  final String status;
  final String? resolutionNote;
  final int creditAmount;

  factory OrderReport.fromJson(Map<String, dynamic> json) => OrderReport(
    message: json['message'] as String,
    status: json['status'] as String,
    resolutionNote: json['resolution_note'] as String?,
    creditAmount: json['credit_amount'] as int,
  );
}

class ServiceOrder {
  const ServiceOrder({
    required this.orderId,
    required this.amenityName,
    required this.status,
    required this.dropOffDate,
    required this.estimatedCount,
    required this.lines,
    required this.total,
    required this.expectedReadyAt,
    required this.collectedAt,
    required this.charged,
    required this.canCancel,
    required this.canReport,
    required this.report,
  });

  final String orderId;
  final String amenityName;

  /// `requested`, `received`, `in_progress`, `ready`, `collected` or `cancelled`.
  final String status;
  final String dropOffDate;
  final int estimatedCount;
  final List<OrderLine> lines;
  final int total;
  final DateTime? expectedReadyAt;
  final DateTime? collectedAt;
  final bool charged;
  final bool canCancel;
  final bool canReport;
  final OrderReport? report;

  bool get isOpen =>
      const ['requested', 'received', 'in_progress', 'ready'].contains(status);

  /// Still worth showing up front: open, or something can be or has been reported.
  bool get needsAttention => isOpen || canReport || report != null;

  factory ServiceOrder.fromJson(Map<String, dynamic> json) {
    DateTime? instant(String key) =>
        json[key] == null ? null : DateTime.parse(json[key] as String);
    return ServiceOrder(
      orderId: json['order_id'] as String,
      amenityName: json['amenity_name'] as String,
      status: json['status'] as String,
      dropOffDate: json['drop_off_date'] as String,
      estimatedCount: json['estimated_count'] as int,
      lines: (json['lines'] as List)
          .map((l) => OrderLine.fromJson(l as Map<String, dynamic>))
          .toList(),
      total: json['total'] as int,
      expectedReadyAt: instant('expected_ready_at'),
      collectedAt: instant('collected_at'),
      charged: json['charged'] as bool,
      canCancel: json['can_cancel'] as bool,
      canReport: json['can_report'] as bool,
      report: json['report'] == null
          ? null
          : OrderReport.fromJson(json['report'] as Map<String, dynamic>),
    );
  }
}

/// The code to show at the desk.
class ResidentCode {
  const ResidentCode({required this.code, required this.qrPayload});

  final String code;
  final String qrPayload;

  factory ResidentCode.fromJson(Map<String, dynamic> json) => ResidentCode(
    code: json['code'] as String,
    qrPayload: json['qr_payload'] as String,
  );
}
