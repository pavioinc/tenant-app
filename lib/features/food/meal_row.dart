import 'package:material_ui/material_ui.dart';
import '../../l10n/l10n.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../payments/money.dart';
import 'food_models.dart';
import 'food_times.dart';
import 'veg_mark.dart';

/// One meal on the day's line: when it is served, what it is, whether the resident is
/// eating it, and until when that can change. A null callback disables its button.
class MealRow extends StatelessWidget {
  const MealRow({
    super.key,
    required this.meal,
    required this.now,
    required this.last,
    required this.onSkip,
    required this.onCancelOrder,
    required this.onAddExtra,
  });

  final Meal meal;
  final DateTime now;
  final bool last;

  /// Called with true to skip the meal, false to eat it after all.
  final ValueChanged<bool>? onSkip;
  final ValueChanged<Preorder>? onCancelOrder;
  final VoidCallback? onAddExtra;

  /// Whether something will be on the resident's plate.
  bool get _eating =>
      meal.orders.isNotEmpty || (meal.covered && !meal.skipped && !meal.paused);

  String? _standing(AppLocalizations l10n) {
    if (meal.collected) return l10n.foodStandingCollected;
    if (!meal.covered) return null;
    if (meal.paused) return l10n.foodStandingPaused;
    if (meal.skipped) return l10n.foodStandingSkipped;
    return l10n.foodStandingOnPlan;
  }

  @override
  Widget build(BuildContext context) {
    final muted = PavioText.bodySmall.copyWith(color: PavioColors.ink500);
    final l10n = context.l10n;
    final standing = _standing(l10n);
    final canChange = meal.open && !meal.collected;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _rail(),
          const SizedBox(width: PavioSpacing.s12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: PavioSpacing.s24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(meal.name, style: PavioText.h3),
                  Text(
                    '${mealTime(meal.servesFrom)} – ${mealTime(meal.servesTo)}',
                    style: muted,
                  ),
                  const SizedBox(height: PavioSpacing.s8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (meal.veg != null) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: PavioSpacing.s4),
                          child: VegMark(veg: meal.veg!),
                        ),
                        const SizedBox(width: PavioSpacing.s8),
                      ],
                      Expanded(
                        child: Text(
                          meal.dishes ?? l10n.foodMenuNotSet,
                          style: meal.dishes == null ? muted : PavioText.body,
                        ),
                      ),
                    ],
                  ),
                  if (standing != null)
                    Text(
                      standing,
                      style: PavioText.sectionTitle.copyWith(
                        color: _eating || meal.collected
                            ? PavioColors.primary700
                            : PavioColors.ink500,
                      ),
                    ),
                  for (final order in meal.orders) _order(l10n, order),
                  Text(
                    meal.open
                        ? l10n.foodChangeUntil(cutoffWords(meal.cutoffAt, now))
                        : l10n.foodClosedForChanges,
                    style: PavioText.caption,
                  ),
                  Wrap(
                    spacing: PavioSpacing.s8,
                    children: [
                      if (canChange && meal.covered && !meal.paused)
                        TextButton(
                          style: flushButton,
                          onPressed: onSkip == null
                              ? null
                              : () => onSkip!(!meal.skipped),
                          child: Text(
                            meal.skipped
                                ? l10n.foodEatAfterAll
                                : l10n.foodSkipThisMeal,
                          ),
                        ),
                      if (canChange && meal.extras.isNotEmpty)
                        TextButton(
                          style: flushButton,
                          onPressed: onAddExtra,
                          child: Text(l10n.foodOrderExtra),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _order(AppLocalizations l10n, Preorder order) => Row(
    children: [
      Expanded(
        child: Text.rich(
          TextSpan(
            text: '${withQuantity(order.itemName, order.quantity)}  ',
            style: PavioText.sectionTitle,
            children: [
              TextSpan(
                text: formatPaise(order.amount),
                style: PavioText.sectionTitle.copyWith(
                  color: PavioColors.gold800,
                ),
              ),
            ],
          ),
        ),
      ),
      if (order.canCancel)
        TextButton(
          onPressed: onCancelOrder == null ? null : () => onCancelOrder!(order),
          child: Text(l10n.commonCancel),
        ),
    ],
  );

  /// The day runs down the left: a dot for each meal, filled when there is food coming.
  Widget _rail() => Column(
    children: [
      Container(
        width: PavioSpacing.s16,
        height: PavioSpacing.s16,
        margin: const EdgeInsets.only(top: PavioSpacing.s4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _eating ? PavioColors.primary700 : PavioColors.white,
          border: Border.all(
            color: _eating ? PavioColors.primary700 : PavioColors.ink300,
            width: 2,
          ),
        ),
      ),
      if (!last) Expanded(child: Container(width: 2, color: PavioColors.line)),
    ],
  );
}
