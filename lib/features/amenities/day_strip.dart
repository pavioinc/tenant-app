import 'package:material_ui/material_ui.dart';
import '../../l10n/l10n.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import 'amenities_repository.dart';
import 'slot_times.dart';

/// What is left of a day, drawn as a line: one piece per slot, in order. The same idea as
/// the day board staff see on the web.
class DayStrip extends StatelessWidget {
  const DayStrip({super.key, required this.slots});

  final List<Slot> slots;

  static Color _colour(Slot slot) {
    if (slot.mine) return PavioColors.primary700;
    return slot.freeUnits.isEmpty ? PavioColors.ink300 : PavioColors.primary100;
  }

  @override
  Widget build(BuildContext context) {
    final free = slots.where((s) => !s.mine && s.freeUnits.isNotEmpty).length;
    return Semantics(
      label: context.l10n.amenitiesStripSemantics(free, slots.length),
      excludeSemantics: true,
      child: Column(
        children: [
          Row(
            children: [
              for (final slot in slots)
                Expanded(
                  child: Container(
                    height: PavioSpacing.s12,
                    margin: const EdgeInsets.only(right: 2),
                    decoration: BoxDecoration(
                      color: _colour(slot),
                      borderRadius: BorderRadius.circular(PavioRadius.sm),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: PavioSpacing.s4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(clockTime(slots.first.startsAt), style: PavioText.caption),
              Text(clockTime(slots.last.endsAt), style: PavioText.caption),
            ],
          ),
        ],
      ),
    );
  }
}
