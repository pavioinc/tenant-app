import 'package:material_ui/material_ui.dart';
import '../../core/date_utils.dart';
import '../../l10n/l10n.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../amenities/slot_times.dart';
import '../payments/money.dart';
import '../payments/payments_repository.dart';
import '../rental/rental_repository.dart';

/// The solid green block at the top of Home: who and where the resident is, then whether
/// they owe anything. Its height answers that before a word is read.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.name,
    this.bed,
    this.onAccount,
    this.child,
  });

  final String name;
  final BedInfo? bed;

  /// Only for a resident who is not connected yet, who has no account row below.
  final VoidCallback? onAccount;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: PavioColors.primary800,
      padding: const EdgeInsets.fromLTRB(
        PavioSpacing.s20,
        PavioSpacing.s16,
        PavioSpacing.s20,
        PavioSpacing.s24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The plate drops below the name rather than squeeze it when text is large.
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: PavioSpacing.s12,
              runSpacing: PavioSpacing.s12,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.homeGreeting,
                      style: PavioText.body.copyWith(
                        color: PavioColors.primary100,
                      ),
                    ),
                    Text(
                      name,
                      style: PavioText.h1.copyWith(color: PavioColors.white),
                    ),
                  ],
                ),
                if (bed != null) _DoorPlate(bed: bed!),
                if (onAccount != null)
                  IconButton(
                    key: const Key('user-menu-button'),
                    icon: const Icon(Icons.person_outline),
                    color: PavioColors.white,
                    tooltip: context.l10n.homeAccount,
                    onPressed: onAccount,
                  ),
              ],
            ),
          ),
          if (child != null) ...[
            const SizedBox(height: PavioSpacing.s24),
            child!,
          ],
        ],
      ),
    );
  }
}

/// "Room 204" whether the hostel calls the room "204" or "Room 204". [kind] is the English
/// word the hostel may have typed; [named] puts the word, in the app's language, before the
/// name.
String _named(String kind, String value, String Function(String) named) =>
    value.toLowerCase().startsWith(kind.toLowerCase()) ? value : named(value);

/// The room and bed, drawn like the plate on the door.
class _DoorPlate extends StatelessWidget {
  const _DoorPlate({required this.bed});

  final BedInfo bed;

  @override
  Widget build(BuildContext context) {
    final room = _named('Room', bed.roomName, context.l10n.homeRoom);
    final place = _named('Bed', bed.label, context.l10n.homeBed);
    return Semantics(
      label: '$room, $place',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minWidth: 88, maxWidth: 220),
        padding: const EdgeInsets.symmetric(
          horizontal: PavioSpacing.s12,
          vertical: PavioSpacing.s8,
        ),
        decoration: BoxDecoration(
          color: PavioColors.white,
          borderRadius: BorderRadius.circular(PavioRadius.md),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(room, style: PavioText.h3, textAlign: TextAlign.center),
            Text(
              place,
              style: PavioText.label.copyWith(color: PavioColors.ink500),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// What the resident owes. [invoices] is null until the first answer; [failed] with no
/// [invoices] means there has never been one, which must not read as "paid up".
///
/// A non-null [savedAt] means [invoices] is the copy kept from [savedAt], not today's
/// answer. It says so, and never lets a saved "All paid up" pass for current: it reads
/// "Updating…" while the server is asked, and if the server cannot be reached ([failed]),
/// when the figure was last checked.
class RentStatement extends StatelessWidget {
  const RentStatement({
    super.key,
    required this.invoices,
    required this.failed,
    required this.now,
    required this.onPay,
    required this.onRetry,
    this.savedAt,
  });

  final PendingInvoices? invoices;
  final bool failed;
  final DateTime? savedAt;
  final DateTime now;
  final VoidCallback onPay;
  final VoidCallback onRetry;

  static final _quiet = PavioText.body.copyWith(color: PavioColors.primary100);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final invoices = this.invoices;
    if (invoices == null) {
      if (!failed) return Text(l10n.homeCheckingRent, style: _quiet);
      return Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: PavioSpacing.s8,
        children: [
          Text(l10n.homeRentLoadFailed, style: _quiet),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(foregroundColor: PavioColors.white),
            child: Text(l10n.homeTryAgain),
          ),
        ],
      );
    }
    final statement = _statement(invoices, l10n);
    final savedAt = this.savedAt;
    if (savedAt == null) return statement;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        statement,
        const SizedBox(height: PavioSpacing.s12),
        if (failed)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.homeLastChecked(formatSyncedAt(savedAt)),
                style: _quiet,
              ),
              // Lined up with the text above; the tap area stays full size.
              TextButton(
                onPressed: onRetry,
                style: TextButton.styleFrom(
                  foregroundColor: PavioColors.white,
                  padding: EdgeInsets.zero,
                  alignment: Alignment.centerLeft,
                ),
                child: Text(l10n.homeTryAgain),
              ),
            ],
          )
        else
          Text(l10n.homeUpdating, style: _quiet),
      ],
    );
  }

  Widget _statement(PendingInvoices invoices, AppLocalizations l10n) {
    if (invoices.totalDue <= 0) {
      return Row(
        children: [
          const Icon(Icons.check_circle, color: PavioColors.positiveTint),
          const SizedBox(width: PavioSpacing.s8),
          Expanded(
            child: Text(
              l10n.homeAllPaidUp,
              style: PavioText.h3.copyWith(color: PavioColors.white),
            ),
          ),
        ],
      );
    }

    final amount = formatPaise(invoices.totalDue);
    final dates = invoices.invoices.map((i) => i.dueDate).toList()..sort();
    final earliest = dates.isEmpty ? null : dates.first;
    final today = indiaDay(now);
    final overdue = earliest != null && earliest.compareTo(today) < 0;
    final when = earliest == null
        ? l10n.homeDueNow
        : overdue
        ? l10n.homeOverdueSince(formatDueDate(earliest))
        : earliest == today
        ? l10n.homeDueToday
        : l10n.homeDueBy(formatDueDate(earliest));
    final bills = invoices.invoices.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: overdue ? _OverdueChip(when) : Text(when, style: _quiet),
        ),
        const SizedBox(height: PavioSpacing.s4),
        // A large amount shrinks to fit rather than breaking across lines.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(amount, style: PavioText.amount),
        ),
        if (bills > 1) Text(l10n.homeAcrossBills(bills), style: _quiet),
        const SizedBox(height: PavioSpacing.s16),
        ElevatedButton(
          onPressed: onPay,
          style: ElevatedButton.styleFrom(
            backgroundColor: PavioColors.gold500,
            foregroundColor: PavioColors.goldTextOn,
          ),
          child: Text(l10n.homePayAmount(amount)),
        ),
      ],
    );
  }
}

class _OverdueChip extends StatelessWidget {
  const _OverdueChip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: PavioSpacing.s12,
        vertical: PavioSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: PavioColors.negativeTint,
        borderRadius: BorderRadius.circular(PavioRadius.md),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline,
            size: 16,
            color: PavioColors.negativeTextOnTint,
          ),
          const SizedBox(width: PavioSpacing.s8),
          Flexible(
            child: Text(
              text,
              style: PavioText.label.copyWith(
                color: PavioColors.negativeTextOnTint,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
