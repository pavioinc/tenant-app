import 'package:material_ui/material_ui.dart';
import '../../core/api_client.dart';
import '../../l10n/l10n.dart';
import '../../theme/pavio_colors.dart';
import '../../theme/pavio_spacing.dart';
import '../../theme/pavio_text_styles.dart';
import '../../widgets/pavio_button.dart';
import '../auth/auth_repository.dart';
import '../payments/money.dart';
import 'food_repository.dart';
import 'food_times.dart';
import 'veg_mark.dart';

/// Orders something extra for one meal. Pops with the new overview once it is placed.
class ExtraSheet extends StatefulWidget {
  const ExtraSheet({
    super.key,
    required this.auth,
    required this.repository,
    required this.meal,
    required this.date,
    required this.clock,
  });

  final AuthRepository auth;
  final FoodRepository repository;
  final Meal meal;
  final String date;
  final DateTime Function() clock;

  @override
  State<ExtraSheet> createState() => _ExtraSheetState();
}

class _ExtraSheetState extends State<ExtraSheet> {
  Extra? _item;
  int _quantity = 1;
  // Kept while the order stays the same, so that trying again cannot order twice.
  String _key = newIdempotencyKey();
  bool _sending = false;
  Object? _error;

  int get _most {
    final left = _item?.left;
    return left == null || left > 20 ? 20 : left;
  }

  void _choose(Extra item, int quantity) => setState(() {
    _item = item;
    _quantity = quantity;
    _key = newIdempotencyKey();
    _error = null;
  });

  Future<void> _send() async {
    setState(() => _sending = true);
    try {
      final session = await widget.auth.currentSession();
      if (session == null) throw StateError('no active session');
      final overview = await widget.repository.order(
        session.accessToken,
        itemId: _item!.itemId,
        date: widget.date,
        quantity: _quantity,
        idempotencyKey: _key,
      );
      if (mounted) Navigator.of(context).pop(overview);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = _error;
    // English puts the meal mid-sentence in small letters; other languages keep the name as is.
    final mealName = l10n.localeName == 'en'
        ? widget.meal.name.toLowerCase()
        : widget.meal.name;
    final item = _item;
    final now = widget.clock();
    final muted = PavioText.bodySmall.copyWith(color: PavioColors.ink500);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          PavioSpacing.s16,
          0,
          PavioSpacing.s16,
          PavioSpacing.s16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.foodExtraWith(mealName, dayInWords(widget.date, now)),
              style: PavioText.h3,
            ),
            const SizedBox(height: PavioSpacing.s8),
            for (final extra in widget.meal.extras) _choice(l10n, extra, muted),
            if (item != null) ...[
              const SizedBox(height: PavioSpacing.s8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: l10n.foodOneLess,
                    onPressed: _quantity > 1
                        ? () => _choose(item, _quantity - 1)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  SizedBox(
                    width: PavioSpacing.s48,
                    child: Text(
                      '$_quantity',
                      style: PavioText.h2,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.foodOneMore,
                    onPressed: _quantity < _most
                        ? () => _choose(item, _quantity + 1)
                        : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ],
            const SizedBox(height: PavioSpacing.s8),
            Text(
              l10n.foodGoesOnInvoice(cutoffWords(widget.meal.cutoffAt, now)),
              style: muted,
            ),
            if (failure != null)
              Text(
                failure is ApiException
                    ? failure.message
                    : l10n.foodOrderFailed,
                style: PavioText.body.copyWith(
                  color: PavioColors.negativeTextOnTint,
                ),
              ),
            const SizedBox(height: PavioSpacing.s12),
            PavioPrimaryButton(
              label: item == null
                  ? l10n.foodChooseItem
                  : l10n.foodOrderFor(formatPaise(item.price * _quantity)),
              loading: _sending,
              loadingLabel: l10n.foodOrdering,
              onPressed: item == null ? null : _send,
            ),
          ],
        ),
      ),
    );
  }

  Widget _choice(AppLocalizations l10n, Extra extra, TextStyle muted) {
    final soldOut = extra.left == 0;
    final chosen = _item?.itemId == extra.itemId;
    final radius = BorderRadius.circular(PavioRadius.card);
    return Padding(
      padding: const EdgeInsets.only(bottom: PavioSpacing.s8),
      child: Semantics(
        selected: chosen,
        child: Material(
          color: chosen ? PavioColors.primary50 : PavioColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: chosen ? PavioColors.primary700 : PavioColors.line,
            ),
          ),
          child: ListTile(
            enabled: !soldOut,
            onTap: () => _choose(extra, 1),
            leading: VegMark(veg: extra.veg),
            title: Text(extra.name, style: PavioText.sectionTitle),
            subtitle: extra.left == null
                ? null
                : Text(
                    soldOut
                        ? l10n.foodSoldOut
                        : l10n.foodLeftCount(extra.left!),
                    style: muted,
                  ),
            trailing: Text(
              formatPaise(extra.price),
              style: PavioText.sectionTitle.copyWith(
                color: PavioColors.gold800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
