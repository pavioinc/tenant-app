import 'package:material_ui/material_ui.dart';
import '../../core/date_utils.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../payments/money.dart';
import 'amenities_repository.dart';
import 'slot_times.dart';

const _steps = ['Asked', 'With staff', 'Ready', 'Collected'];

int _stepOf(String status) => switch (status) {
  'requested' => 0,
  'received' || 'in_progress' => 1,
  'ready' => 2,
  _ => 3,
};

/// One laundry or ironing order: where it has got to, drawn as a line, what it comes to,
/// and what the resident can do about it.
class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    required this.now,
    required this.onCancel,
    required this.onReport,
  });

  final ServiceOrder order;
  final DateTime now;

  /// Null while another change is being sent.
  final VoidCallback? onCancel;
  final VoidCallback? onReport;

  String get _state {
    switch (order.status) {
      case 'requested':
        return 'Drop off ${_day(order.dropOffDate)}, about ${order.estimatedCount} things';
      case 'ready':
        return 'Ready to collect. Show your code at the desk.';
      case 'collected':
        return 'Collected ${formatDisplayDate(indiaDay(order.collectedAt!))}';
      default:
        final due = order.expectedReadyAt;
        return due == null
            ? 'With staff'
            : 'Ready by ${_day(indiaDay(due))}, ${clockTime(due)}';
    }
  }

  /// "today", "tomorrow" or "Sat 19".
  String _day(String day) {
    final label = dayLabel(day, now);
    return label == 'Today' || label == 'Tomorrow'
        ? label.toLowerCase()
        : label;
  }

  @override
  Widget build(BuildContext context) {
    final step = _stepOf(order.status);
    final muted = PavioText.bodySmall.copyWith(color: PavioColors.ink500);
    final report = order.report;
    return Container(
      key: Key('order-${order.orderId}'),
      margin: const EdgeInsets.only(bottom: PavioSpacing.s12),
      padding: const EdgeInsets.all(PavioSpacing.s16),
      decoration: BoxDecoration(
        color: PavioColors.white,
        borderRadius: BorderRadius.circular(PavioRadius.card),
        border: Border.all(color: PavioColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(order.amenityName, style: PavioText.h3)),
              if (order.total > 0)
                Text(
                  formatPaise(order.total),
                  style: PavioText.h3.copyWith(color: PavioColors.gold800),
                ),
            ],
          ),
          const SizedBox(height: PavioSpacing.s12),
          Semantics(
            label: '${_steps[step]}, step ${step + 1} of ${_steps.length}',
            excludeSemantics: true,
            child: Column(
              children: [
                Row(
                  children: [
                    for (var i = 0; i < _steps.length; i++)
                      Expanded(
                        child: Container(
                          height: PavioSpacing.s8,
                          margin: const EdgeInsets.only(right: 2),
                          decoration: BoxDecoration(
                            color: i <= step
                                ? PavioColors.primary700
                                : PavioColors.primary100,
                            borderRadius: BorderRadius.circular(PavioRadius.sm),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: PavioSpacing.s4),
                Row(
                  children: [
                    for (var i = 0; i < _steps.length; i++)
                      Expanded(
                        child: Text(
                          _steps[i],
                          style: i == step
                              ? PavioText.label
                              : PavioText.caption,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: PavioSpacing.s12),
          Text(_state, style: PavioText.sectionTitle),
          if (order.lines.isNotEmpty)
            Text(
              order.lines.map((line) => line.label).join(', '),
              style: muted,
            ),
          if (order.isOpen && order.charged)
            Text('This is already on your bill.', style: muted),
          if (report != null) ...[
            const SizedBox(height: PavioSpacing.s8),
            Text('You reported: ${report.message}', style: muted),
            Text(
              report.status == 'open'
                  ? 'Waiting for an answer.'
                  : [
                      'Reply: ${report.resolutionNote}',
                      if (report.creditAmount > 0)
                        '${formatPaise(report.creditAmount)} credited.',
                    ].join('\n'),
              style: PavioText.body,
            ),
          ],
          if (order.canCancel || order.canReport)
            Align(
              alignment: Alignment.centerRight,
              child: order.canCancel
                  ? TextButton(
                      onPressed: onCancel,
                      child: const Text('Cancel request'),
                    )
                  : TextButton(
                      onPressed: onReport,
                      child: const Text('Report a problem'),
                    ),
            ),
        ],
      ),
    );
  }
}
