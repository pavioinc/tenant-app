import 'package:material_ui/material_ui.dart';
import '../../core/date_utils.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../payments/money.dart';
import 'food_models.dart';
import 'food_times.dart';

BoxDecoration _card() => BoxDecoration(
  color: PavioColors.white,
  border: Border.all(color: PavioColors.line),
  borderRadius: BorderRadius.circular(PavioRadius.card),
);

String _skipWords(int credit, int? most) {
  final back = credit > 0
      ? 'Skip a meal and get ${formatPaise(credit)} back'
      : 'You can skip meals';
  return most == null ? '$back.' : '$back, up to $most times a month.';
}

/// The plan the resident is on, with its pauses. A null callback disables its button.
class CurrentPlanCard extends StatelessWidget {
  const CurrentPlanCard({
    super.key,
    required this.plan,
    required this.today,
    required this.onPause,
    required this.onEndPause,
    required this.onLeave,
  });

  final MealPlan plan;
  final String today;
  final VoidCallback? onPause;
  final ValueChanged<Pause>? onEndPause;
  final VoidCallback? onLeave;

  @override
  Widget build(BuildContext context) {
    final muted = PavioText.bodySmall.copyWith(color: PavioColors.ink500);
    final ending = plan.endsOn;
    final canPause =
        ending == null || plan.earliestPause.compareTo(ending) <= 0;
    return Container(
      padding: const EdgeInsets.all(PavioSpacing.s16),
      decoration: _card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(plan.name, style: PavioText.h3)),
              Text(
                '${formatPaise(plan.price)} a month',
                style: PavioText.sectionTitle.copyWith(
                  color: PavioColors.gold800,
                ),
              ),
            ],
          ),
          if (ending != null)
            Text('Ends on ${formatDisplayDate(ending)}', style: muted)
          else if (plan.startsOn.compareTo(today) > 0)
            Text('Starts on ${formatDisplayDate(plan.startsOn)}', style: muted),
          if (plan.compulsory)
            Text('Everyone here is on this plan.', style: muted),
          Text(_skipWords(plan.skipCredit, plan.maxSkips), style: muted),
          if (plan.skipsUsed > 0)
            Text(
              plan.maxSkips == null
                  ? '${plan.skipsUsed} skipped this billing period'
                  : '${plan.skipsUsed} of ${plan.maxSkips} skips used this billing period',
              style: muted,
            ),
          for (final pause in plan.pauses)
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Paused ${dayRange(pause.from, pause.to)}',
                    style: PavioText.sectionTitle,
                  ),
                ),
                TextButton(
                  onPressed: onEndPause == null
                      ? null
                      : () => onEndPause!(pause),
                  child: Text(
                    pause.from.compareTo(today) > 0
                        ? 'Cancel pause'
                        : 'End pause',
                  ),
                ),
              ],
            ),
          const SizedBox(height: PavioSpacing.s8),
          Wrap(
            spacing: PavioSpacing.s8,
            children: [
              if (canPause)
                TextButton(
                  style: flushButton,
                  onPressed: onPause,
                  child: const Text('Pause for some days'),
                ),
              if (!plan.compulsory && ending == null)
                TextButton(
                  style: flushButton,
                  onPressed: onLeave,
                  child: const Text('Leave the plan'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A plan the resident can join.
class PlanOfferCard extends StatelessWidget {
  const PlanOfferCard({super.key, required this.offer, required this.onJoin});

  final PlanOffer offer;
  final VoidCallback? onJoin;

  @override
  Widget build(BuildContext context) {
    final muted = PavioText.bodySmall.copyWith(color: PavioColors.ink500);
    return Container(
      padding: const EdgeInsets.all(PavioSpacing.s16),
      decoration: _card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(offer.name, style: PavioText.h3)),
              Text(
                '${formatPaise(offer.price)} a month',
                style: PavioText.sectionTitle.copyWith(
                  color: PavioColors.gold800,
                ),
              ),
            ],
          ),
          Text('${listWords(offer.meals)}, every day', style: PavioText.body),
          Text(_skipWords(offer.skipCredit, offer.maxSkips), style: muted),
          Text(
            'Would start on ${formatDisplayDate(offer.startsOn)}',
            style: muted,
          ),
          const SizedBox(height: PavioSpacing.s12),
          OutlinedButton(onPressed: onJoin, child: Text('Join ${offer.name}')),
        ],
      ),
    );
  }
}
