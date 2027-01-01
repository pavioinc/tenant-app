import 'package:material_ui/material_ui.dart';
import '../core/date_utils.dart';
import '../l10n/l10n.dart';
import '../theme/pavio_colors.dart';
import '../theme/pavio_spacing.dart';
import '../theme/pavio_text_styles.dart';

/// Shown pinned above a screen's scrolling content when it's rendering a cached response
/// instead of a fresh one — see `fetchWithCache` in core/cached_fetch.dart. Every screen
/// places this the same way now (2026-08-31: outside the scrollable, directly above
/// RefreshIndicator/ListView — it used to drift between "pinned" and "scrolls away with
/// the list" screen by screen). [onRetry] gives it an explicit action alongside
/// pull-to-refresh, which is invisible and unavailable while a load is in flight.
class PavioStaleBanner extends StatelessWidget {
  const PavioStaleBanner({super.key, required this.lastSyncedAt, required this.onRetry});

  final DateTime? lastSyncedAt;
  final VoidCallback onRetry;

  static const _retryStyle = TextStyle(
    fontFamily: 'Noto Sans',
    fontFamilyFallback: pavioFontFallback,
    fontSize: 13,
    fontWeight: FontWeight.w700,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final message = Text(
      lastSyncedAt != null ? l10n.staleSince(formatSyncedAt(lastSyncedAt!)) : l10n.staleEarlier,
      style: PavioText.bodySmall.copyWith(color: PavioColors.offlineTextOnTint),
    );
    final retry = TextButton(
      onPressed: onRetry,
      style: TextButton.styleFrom(
        foregroundColor: PavioColors.offlineTextOnTint,
        minimumSize: const Size(48, 32),
        padding: const EdgeInsets.symmetric(horizontal: PavioSpacing.s8),
        textStyle: _retryStyle,
      ),
      child: Text(l10n.commonRetry),
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(PavioSpacing.s12),
      decoration: BoxDecoration(
        color: PavioColors.offlineTint,
        border: Border.all(color: PavioColors.offlineTintBorder),
        borderRadius: BorderRadius.circular(PavioRadius.card),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // A short "Retry" sits beside the message. In a language where the word is long it goes
          // underneath, or it would squeeze the message into a tall narrow column.
          final word = TextPainter(
            text: TextSpan(text: l10n.commonRetry, style: _retryStyle),
            textDirection: TextDirection.ltr,
            textScaler: MediaQuery.textScalerOf(context),
          )..layout();
          final beside = word.width <= constraints.maxWidth / 4;
          word.dispose();
          if (beside) {
            return Row(
              children: [
                Expanded(child: message),
                const SizedBox(width: PavioSpacing.s8),
                retry,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              message,
              Align(alignment: AlignmentDirectional.centerEnd, child: retry),
            ],
          );
        },
      ),
    );
  }
}
