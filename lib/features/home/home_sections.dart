import 'package:material_ui/material_ui.dart';
import '../../l10n/l10n.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../amenities/slot_times.dart';
import '../food/veg_mark.dart';
import 'home_agenda.dart';
import '../../widgets/pavio_fit.dart';

/// Something the resident should act on, with no particular time on it.
class HomeNotice extends StatelessWidget {
  const HomeNotice({
    super.key,
    required this.icon,
    required this.text,
    required this.onTap,
  });

  final IconData icon;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(PavioRadius.card);
    return Padding(
      padding: const EdgeInsets.only(bottom: PavioSpacing.s8),
      child: Material(
        color: PavioColors.warningTint,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: const BorderSide(color: PavioColors.warningTintBorder),
        ),
        child: ListTile(
          shape: RoundedRectangleBorder(borderRadius: radius),
          leading: Icon(icon, color: PavioColors.warningTextOnTint),
          title: PavioWholeWords(
            text,
            style: PavioText.body.copyWith(fontWeight: FontWeight.w600),
          ),
          trailing: const Icon(Icons.chevron_right, color: PavioColors.ink700),
          onTap: onTap,
        ),
      ),
    );
  }
}

/// The resident's next few meals, bookings and laundry on one line of time.
class DayLine extends StatelessWidget {
  const DayLine({
    super.key,
    required this.items,
    required this.now,
    required this.onTap,
  });

  final List<AgendaItem> items;
  final DateTime now;
  final ValueChanged<AgendaItem> onTap;

  @override
  Widget build(BuildContext context) {
    String? day;
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final itemDay = indiaDay(item.at);
      if (itemDay != day) {
        day = itemDay;
        rows.add(
          Padding(
            padding: EdgeInsets.only(
              top: rows.isEmpty ? 0 : PavioSpacing.s8,
              bottom: PavioSpacing.s4,
            ),
            child: Text(dayLabel(itemDay, now), style: PavioText.label),
          ),
        );
      }
      rows.add(
        _DayRow(
          item: item,
          // The line runs between entries of the same day only.
          joins: i + 1 < items.length && indiaDay(items[i + 1].at) == itemDay,
          onTap: () => onTap(item),
        ),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: rows);
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.item, required this.joins, required this.onTap});

  final AgendaItem item;
  final bool joins;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Times are tabular, so the column grows with the phone's text size.
    final timeWidth = MediaQuery.textScalerOf(context).scale(68);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(PavioRadius.md),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: timeWidth,
              child: Padding(
                padding: const EdgeInsets.only(top: PavioSpacing.s12),
                // "Now" is one word in every language, but a long one in some: shrink it to fit
                // rather than break it in the middle.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topRight,
                  child: Text(
                    item.now ? context.l10n.homeNow : clockTime(item.at),
                    textAlign: TextAlign.right,
                    style: PavioText.mono.copyWith(
                      color: item.now
                          ? PavioColors.primary700
                          : PavioColors.ink700,
                      fontWeight: item.now ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 32,
              child: _Rail(filled: item.now, joins: joins),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: PavioSpacing.s8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            item.title,
                            style: PavioText.body.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (item.veg != null) ...[
                          const SizedBox(width: PavioSpacing.s8),
                          VegMark(veg: item.veg!),
                        ],
                      ],
                    ),
                    if (item.detail != null)
                      Text(
                        item.detail!,
                        style: PavioText.bodySmall.copyWith(
                          color: PavioColors.ink700,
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

/// The dot for one entry and the line down to the next.
class _Rail extends StatelessWidget {
  const _Rail({required this.filled, required this.joins});

  final bool filled;
  final bool joins;

  static const _dot = 12.0;
  static const _top = 18.0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        if (joins)
          const Positioned(
            top: _top + _dot,
            bottom: -_top,
            child: SizedBox(
              width: 2,
              child: ColoredBox(color: PavioColors.ink300),
            ),
          ),
        Positioned(
          top: _top,
          child: Container(
            width: _dot,
            height: _dot,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: filled ? PavioColors.primary700 : PavioColors.canvas,
              border: Border.all(color: PavioColors.primary700, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

/// A destination with a line saying how things stand there.
class StayRow extends StatelessWidget {
  const StayRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.status,
  });

  final IconData icon;
  final String label;

  /// Null while unknown, or when its service did not answer.
  final String? status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: PavioSpacing.s16,
            vertical: PavioSpacing.s8,
          ),
          child: Row(
            children: [
              Icon(icon, color: PavioColors.primary700),
              const SizedBox(width: PavioSpacing.s16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: PavioText.body),
                    if (status != null)
                      Text(
                        status!,
                        // Three, so that a date stays whole with larger text.
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: PavioText.bodySmall.copyWith(
                          color: PavioColors.ink500,
                        ),
                      ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: PavioColors.ink500),
            ],
          ),
        ),
      ),
    );
  }
}

typedef Shortcut = ({IconData icon, String label, VoidCallback onTap});

/// Destinations with nothing to report, side by side. Two rows when text is large, or in
/// a language other than English, whose words are too long for a quarter of a phone, so
/// that a word is never squeezed into a sliver.
class ShortcutRow extends StatelessWidget {
  const ShortcutRow({super.key, required this.shortcuts});

  final List<Shortcut> shortcuts;

  @override
  Widget build(BuildContext context) {
    final perRow =
        context.l10n.localeName != 'en' ||
            MediaQuery.textScalerOf(context).scale(13) > 16
        ? 2
        : shortcuts.length;
    return Column(
      children: [
        for (var start = 0; start < shortcuts.length; start += perRow)
          Padding(
            padding: EdgeInsets.only(top: start == 0 ? 0 : PavioSpacing.s8),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = start; i < start + perRow; i++) ...[
                    if (i > start) const SizedBox(width: PavioSpacing.s8),
                    Expanded(
                      child: i < shortcuts.length
                          ? _ShortcutTile(shortcuts[i])
                          : const SizedBox(),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  const _ShortcutTile(this.shortcut);

  final Shortcut shortcut;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(PavioRadius.card);
    return Material(
      color: PavioColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: const BorderSide(color: PavioColors.line),
      ),
      child: InkWell(
        onTap: shortcut.onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: PavioSpacing.s4,
            vertical: PavioSpacing.s12,
          ),
          child: Column(
            children: [
              Icon(shortcut.icon, color: PavioColors.primary700),
              const SizedBox(height: PavioSpacing.s8),
              Text(
                shortcut.label,
                textAlign: TextAlign.center,
                style: PavioText.label,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
