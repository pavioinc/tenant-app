import 'package:material_ui/material_ui.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../payments/money.dart';
import 'amenities_repository.dart';
import 'slot_times.dart';

/// The one booking that matters now: when it is, how long is left to scan, and the button
/// that starts it. Built to be read at arm's length, standing by the machine.
class BookingPass extends StatelessWidget {
  const BookingPass({
    super.key,
    required this.booking,
    required this.now,
    required this.onScan,
    required this.onCancel,
  });

  final Booking booking;
  final DateTime now;

  /// Null while another change is being sent.
  final VoidCallback? onScan;
  final VoidCallback? onCancel;

  /// Time left to scan, or null when scanning would not start the slot yet or any more.
  Duration? get _left {
    final startBy = booking.startBy;
    if (booking.status != 'booked' || startBy == null) return null;
    final opens = booking.startsAt.subtract(const Duration(minutes: 5));
    if (now.isBefore(opens) || now.isAfter(startBy)) return null;
    return startBy.difference(now);
  }

  String get _state {
    if (booking.status == 'in_use') {
      return 'In use until ${clockTime(booking.endsAt)}';
    }
    final left = _left;
    if (left != null) {
      final minutes = (left.inSeconds / 60).ceil();
      return '$minutes min left to scan';
    }
    if (booking.startsAt.isAfter(now)) {
      return 'Starts in ${durationWords(booking.startsAt.difference(now))}';
    }
    return 'The time to scan has passed';
  }

  @override
  Widget build(BuildContext context) {
    final left = _left;
    final window = booking.startBy?.difference(booking.startsAt);
    final soft = PavioText.body.copyWith(color: PavioColors.primary100);
    final light = TextButton.styleFrom(foregroundColor: PavioColors.white);
    return Container(
      key: Key('pass-${booking.bookingId}'),
      padding: const EdgeInsets.all(PavioSpacing.s20),
      decoration: BoxDecoration(
        color: PavioColors.primary800,
        borderRadius: BorderRadius.circular(PavioRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${booking.amenityName}, ${booking.unitLabel}', style: soft),
          Text(
            clockTime(booking.startsAt),
            style: PavioText.display.copyWith(color: PavioColors.white),
          ),
          Text(
            '${dayLabel(indiaDay(booking.startsAt), now)}, until ${clockTime(booking.endsAt)}',
            style: soft,
          ),
          const SizedBox(height: PavioSpacing.s16),
          if (left != null && window != null && window.inSeconds > 0) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(PavioRadius.pill),
              child: LinearProgressIndicator(
                value: (left.inSeconds / window.inSeconds)
                    .clamp(0, 1)
                    .toDouble(),
                minHeight: PavioSpacing.s8,
                color: PavioColors.white,
                backgroundColor: PavioColors.primary600,
                semanticsLabel: 'Time left to scan',
              ),
            ),
            const SizedBox(height: PavioSpacing.s8),
          ],
          Text(
            _state,
            style: PavioText.sectionTitle.copyWith(color: PavioColors.white),
          ),
          if (booking.status == 'booked') ...[
            if (booking.price > 0)
              Text(
                '${formatPaise(booking.price)} goes on your next invoice when you start.',
                style: PavioText.bodySmall.copyWith(
                  color: PavioColors.primary100,
                ),
              ),
            const SizedBox(height: PavioSpacing.s16),
            if (left != null)
              FilledButton.icon(
                onPressed: onScan,
                style: FilledButton.styleFrom(
                  backgroundColor: PavioColors.white,
                  foregroundColor: PavioColors.primary800,
                  minimumSize: const Size.fromHeight(
                    PavioSpacing.buttonHeightMobile + PavioSpacing.s8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(PavioRadius.button),
                  ),
                ),
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Scan to start'),
              ),
            Wrap(
              // On its own, cancelling sits centred under the scan button.
              alignment: left != null
                  ? WrapAlignment.center
                  : WrapAlignment.spaceBetween,
              children: [
                // The phone's clock may be off, so scanning is always offered; the
                // server decides whether it counts.
                if (left == null)
                  TextButton.icon(
                    onPressed: onScan,
                    style: light,
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text('Scan a machine'),
                  ),
                if (booking.canCancel)
                  TextButton(
                    onPressed: onCancel,
                    style: light,
                    child: const Text('Cancel booking'),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
