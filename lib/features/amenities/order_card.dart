import 'dart:math';

import 'package:material_ui/material_ui.dart';
import '../../core/date_utils.dart';
import '../../l10n/l10n.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../../widgets/pavio_fit.dart';
import '../payments/money.dart';
import 'amenities_repository.dart';
import 'slot_times.dart';

List<String> _stepNames(AppLocalizations l10n) => [
  l10n.amenitiesStepAsked,
  l10n.amenitiesStepWithStaff,
  l10n.amenitiesStepReady,
  l10n.amenitiesCollected,
];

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

  String _state(AppLocalizations l10n) {
    switch (order.status) {
      case 'requested':
        return l10n.amenitiesDropOffAbout(
          dayInWords(order.dropOffDate, now),
          order.estimatedCount,
        );
      case 'ready':
        return l10n.amenitiesReadyToCollect;
      case 'collected':
        return l10n.amenitiesCollectedOn(
          formatDisplayDate(indiaDay(order.collectedAt!)),
        );
      default:
        final due = order.expectedReadyAt;
        return due == null
            ? l10n.amenitiesStepWithStaff
            : l10n.amenitiesReadyBy(
                dayInWords(indiaDay(due), now),
                clockTime(due),
              );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final steps = _stepNames(l10n);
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
            label: l10n.amenitiesStepSemantics(
              steps[step],
              step + 1,
              steps.length,
            ),
            excludeSemantics: true,
            child: _Steps(names: steps, step: step),
          ),
          const SizedBox(height: PavioSpacing.s12),
          Text(_state(l10n), style: PavioText.sectionTitle),
          if (order.lines.isNotEmpty)
            Text(
              order.lines.map((line) => line.labelIn(l10n)).join(', '),
              style: muted,
            ),
          if (order.isOpen && order.charged)
            Text(l10n.amenitiesAlreadyOnBill, style: muted),
          if (report != null) ...[
            const SizedBox(height: PavioSpacing.s8),
            Text(l10n.amenitiesYouReported(report.message), style: muted),
            Text(
              report.status == 'open'
                  ? l10n.amenitiesWaitingAnswer
                  : [
                      l10n.amenitiesReply('${report.resolutionNote}'),
                      if (report.creditAmount > 0)
                        l10n.amenitiesCredited(
                          formatPaise(report.creditAmount),
                        ),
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
                      child: Text(l10n.amenitiesCancelRequest),
                    )
                  : TextButton(
                      onPressed: onReport,
                      child: Text(l10n.amenitiesReportProblem),
                    ),
            ),
        ],
      ),
    );
  }
}

/// How far the order has got: a bar in four parts with a name under each.
class _Steps extends StatelessWidget {
  const _Steps({required this.names, required this.step});

  final List<String> names;
  final int step;

  /// Between one name and the next.
  static const _gap = PavioSpacing.s4;

  @override
  Widget build(BuildContext context) {
    // As Text draws them: the theme adds spacing between letters, which counts in a width.
    final styles = [
      for (var i = 0; i < names.length; i++)
        DefaultTextStyle.of(context).style.merge(i == step ? PavioText.label : PavioText.caption),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        // Four equal parts, unless a word of some name is wider than its quarter. Then each
        // part is as wide as its longest word, and the names are a little smaller if that is
        // still too much. If they would have to be too small to read, each has its own line.
        final words = [
          for (var i = 0; i < names.length; i++) widestWordWidth(context, names[i], styles[i]),
        ];
        final quarter = constraints.maxWidth / names.length;
        final equal = words.every((w) => w + _gap < quarter);
        final room = constraints.maxWidth - names.length * _gap - 1;
        final shrink = equal ? 1.0 : min(1.0, room / words.reduce((a, b) => a + b));
        Color fill(int i) => i <= step ? PavioColors.primary700 : PavioColors.primary100;
        Widget bar(int i) => Container(
          height: PavioSpacing.s8,
          margin: const EdgeInsets.only(right: 2),
          decoration: BoxDecoration(
            color: fill(i),
            borderRadius: BorderRadius.circular(PavioRadius.sm),
          ),
        );
        if (shrink < PavioShrink.floor) {
          return Column(
            children: [
              for (var i = 0; i < names.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: PavioSpacing.s4),
                  child: Row(
                    children: [
                      SizedBox(width: PavioSpacing.s24, child: bar(i)),
                      const SizedBox(width: PavioSpacing.s8),
                      Expanded(child: PavioWholeWords(names[i], style: styles[i])),
                    ],
                  ),
                ),
            ],
          );
        }
        int flex(int i) => equal ? 1 : ((words[i] * shrink + _gap) * 100).floor();
        return Column(
          children: [
            Row(
              children: [
                for (var i = 0; i < names.length; i++)
                  Expanded(flex: flex(i), child: bar(i)),
              ],
            ),
            const SizedBox(height: PavioSpacing.s4),
            Row(
              children: [
                for (var i = 0; i < names.length; i++)
                  Expanded(
                    flex: flex(i),
                    child: Padding(
                      padding: const EdgeInsets.only(right: _gap),
                      child: Text(
                        names[i],
                        textScaler: shrink < 1 ? TextScaler.noScaling : null,
                        style: shrink < 1 ? shrunkStyle(context, styles[i], shrink) : styles[i],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}
