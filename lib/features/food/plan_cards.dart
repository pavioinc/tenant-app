import 'package:material_ui/material_ui.dart';
import '../../core/date_utils.dart';
import '../../l10n/l10n.dart';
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

String _skipWords(AppLocalizations l10n, int credit, int? most) {
  if (credit > 0) {
    final amount = formatPaise(credit);
    return most == null
        ? l10n.foodSkipCredit(amount)
        : l10n.foodSkipCreditLimited(amount, most);
  }
  return most == null
      ? l10n.foodSkipAllowed
      : l10n.foodSkipAllowedLimited(most);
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
    final l10n = context.l10n;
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
                l10n.foodPricePerMonth(formatPaise(plan.price)),
                style: PavioText.sectionTitle.copyWith(
                  color: PavioColors.gold800,
                ),
              ),
            ],
          ),
          if (ending != null)
            Text(l10n.foodEndsOn(formatDisplayDate(ending)), style: muted)
          else if (plan.startsOn.compareTo(today) > 0)
            Text(
              l10n.foodStartsOn(formatDisplayDate(plan.startsOn)),
              style: muted,
            ),
          if (plan.compulsory) Text(l10n.foodEveryoneOnPlan, style: muted),
          Text(_skipWords(l10n, plan.skipCredit, plan.maxSkips), style: muted),
          if (plan.skipsUsed > 0)
            Text(
              plan.maxSkips == null
                  ? l10n.foodSkippedThisPeriod(plan.skipsUsed)
                  : l10n.foodSkipsUsed(plan.skipsUsed, plan.maxSkips!),
              style: muted,
            ),
          // The button drops to its own line where the words leave it no room.
          for (final pause in plan.pauses)
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.foodPausedRange(dayRange(pause.from, pause.to)),
                  style: PavioText.sectionTitle,
                ),
                TextButton(
                  onPressed: onEndPause == null
                      ? null
                      : () => onEndPause!(pause),
                  child: Text(
                    pause.from.compareTo(today) > 0
                        ? l10n.foodCancelPause
                        : l10n.foodEndPause,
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
                  child: Text(l10n.foodPauseSomeDays),
                ),
              if (!plan.compulsory && ending == null)
                TextButton(
                  style: flushButton,
                  onPressed: onLeave,
                  child: Text(l10n.foodLeaveThePlan),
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
    final l10n = context.l10n;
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
                l10n.foodPricePerMonth(formatPaise(offer.price)),
                style: PavioText.sectionTitle.copyWith(
                  color: PavioColors.gold800,
                ),
              ),
            ],
          ),
          Text(
            l10n.foodMealsEveryDay(listWords(offer.meals)),
            style: PavioText.body,
          ),
          Text(
            _skipWords(l10n, offer.skipCredit, offer.maxSkips),
            style: muted,
          ),
          Text(
            l10n.foodWouldStartOn(formatDisplayDate(offer.startsOn)),
            style: muted,
          ),
          const SizedBox(height: PavioSpacing.s12),
          OutlinedButton(
            onPressed: onJoin,
            child: Text(l10n.foodJoinNamed(offer.name)),
          ),
        ],
      ),
    );
  }
}
